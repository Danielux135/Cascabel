extends "res://cripta3d/grande/prueba_grande.gd"

## UNA NOCHE · LA ESCENA QUE SE ABRE. La demo del juego nuevo sobre la mesa grande
## (CRIPTA MAYOR): que no se apague la vela. Es la prueba de manos de la mesa
## grande (`grande/prueba_grande.gd`, con su grabadora, su pausa, su paso de FIN a
## otra noche y su jugador automático) sin tocarla, con esto encima:
##
##   · LAS REGLAS de `reglas_noche.gd`, con los números de `numeros.cfg`, que se
##     relee al empezar cada noche (vale desde la siguiente sin cerrar nada).
##   · LA SALA de `mundo_noche.gd`: un candelero colgado de la cámara con el
##     cirio, la esquila, las ánimas y las velitas de hora, y la luz de la noche.
##     Encima de su caja no se escribe nada: los destellos de la vela («+N s»,
##     «−N s») salen siempre en el mismo sitio, justo por encima de la caja y a la
##     derecha de la llama, y el sello y las teclas de la escena de siempre no
##     salen. Con `[ayuda] vela_2d = true`, y mientras se juega y en la pausa en las
##     vistas de la C en las que el candelero no tiene sitio (RASANTE, CORO y
##     PLAZA), UNO U OTRO: sale el panel plano de la prueba de manos, el candelero
##     se esconde entero y los destellos vuelven a su sitio de siempre. En la
##     portada y en el fin, en esas vistas sale el candelero (apagado en el fin).
##   · EL SONIDO de `sonido_noche.gd`: campanadas, horas, alba, cera y vela, y con
##     `[sonido] cripta` lo que enseña la campana (golpe de carga, llamada, soga, raíl
##     fallado, chorro, granos del repique, pozo y derrame). Los sitios que lo piden
##     son los que saben qué ha pasado: `_al_cambiar_campana`, `_al_entrar`,
##     `_al_fallar`, `_al_tocar`, `_golpe`, `derramado` y, cada fotograma, `_process`.
##   · LA PORTADA (el texto de `portada.txt`, y debajo las mejores noches de cada
##     uno, de `records.gd`), LAS PISTAS de las primeras noches y EL CARTEL DE FIN.
##     La portada es para otra persona: la cámara vuelve a SEGUIMIENTO y el
##     marcador, a cero. OTRA NOCHE conserva la cámara; el marcador también empieza
##     a cero.
##   · Del marcador de siempre queda la cifra grande, que aquí es el REPIQUE, sin
##     caza ni «BOLA n». El bloque de la campana (con sus pies sacados de la tabla
##     `tocan`), los «+N s» / «−N s» de la vela y las cinco pistas de la campana
##     (carga, armada, toque, bola perdida y ánimas) ya NO salen de serie: cada uno
##     vuelve con su interruptor de `numeros.cfg` (`[pantalla] letrero_campana`,
##     `[pantalla] segundos_vela`, `[ayuda] pistas_campana`), todos a `true` es la
##     demo del 7-dic. Salen siempre la pista de lanzar y el aviso del alba.
##   · LO QUE SE LEE DE LAS MEJORAS (22-dic), todo apagado de serie: al coger una, su
##     nombre y lo que hace junto a la vela (`[mejoras] letrero` ≥ 1); lo que da una fila
##     con la de la vela, «+12 s» o «NO CABE MÁS VELA», y con la misma línea (`[mejoras]
##     se_nota`) «NO SE GASTA VELA» mientras el pabilo la guarda y «EL CUENCO GUARDA TU
##     REPIQUE» cuando salva una bola; la pausa que dice cómo vas (`[ayuda] pausa_explica`); y el cartel del final que las nombra, con uno
##     corto al dejar la noche (`[fin] cuenta_mejoras`). Los nombres y las frases salen
##     SIEMPRE de `mejoras_noche.gd` (`nombre_de` y `frase_de`). Y su sonido
##     (`[sonido] mejoras`), que se pide desde aquí. Y al perder la bola, encima del número
##     del repique, qué parte se ha ido con ella (`[sala] derrame_visible`).
##   · EL LIBRO (22-dic), con `[libro] encendido`: las misiones y la cera de quien juega, que
##     se leen de sus grabaciones al empezar cada noche (`progreso.gd`) y salen junto a la
##     vela (`[libro] linea`), en la pausa, en el cartel del final (y en el corto de dejarla,
##     que con libro sale siempre) y en la portada; y una vela en la sala por cada cera.
##     Apagado no se crea nada ni se graba un renglón más.
##   · LO QUE DESPIERTA LA CERA (23-dic), con `[libro] despertares` y libro: la regla y sus
##     textos son de `reglas_noche.gd`; aquí se dice. En la portada, cuánta falta para lo
##     siguiente; al empezar, el letrero de junto a la vela; cuando algo actúa, su aviso; en la
##     pausa que explica, lo que está despierto y lo que falta; y en los dos carteles del final,
##     lo que esta noche ha despertado. En la portada todo duerme (`ReglasNoche.dormir`).
##   · LA GUÍA (23-dic), con `[ayuda] pistas_guia`: once pistas cortas en lugar de las cinco de
##     la campana, cada una cuando pasa su cosa, una vez por noche y con 7 s entre dos. El texto
##     se decide al enseñarlo (`_texto_guia`): si ya no es verdad, no sale. Solo mira y escribe.
##
##     Godot --path <repo> res://cripta3d/una_noche/una_noche.tscn
##     (o `cripta3d/una_noche/JUGAR_UNA_NOCHE.bat`)
##
## TECLAS
##   en la portada   D · F · O eligen quién juega; ENTER, la última persona
##   jugando         A / D palas · ESPACIO (mantenido) lanza · P o ESC pausa
##   en la pausa     ENTER o P sigue · ESC deja la noche y vuelve a la portada (con
##                   `[fin] cuenta_mejoras` o con libro, antes sale un cartel corto: ESC, portada)
##   al acabar       ENTER otra noche · ESC portada
##   siempre         C cámara (sin la vista CRIATURA) · G gráficos · H ayuda ·
##                   F12 captura · Alt+F4 salir. La X no hace nada.
##
## OPCIONES (detrás de `--`), además de las de la prueba (`--registro=`,
## `--persona=`, `--auto=noche:N`) y las de la escena de siempre. Con `--auto=`
## hace falta `--registro=`: sin él no juega sola (grabaría en las partidas de
## verdad) y se queda en la portada.
##   --numeros=RUTA       otro fichero de números (por defecto, `numeros.cfg`)
##   --portada=RUTA       otro texto de portada (por defecto, `portada.txt`)
##   --tope-noche=S       solo con `--auto`: cada noche se apaga a los S s
##   --sin-pausa-foco     no pausar al perder el foco la ventana
##
## No sale sola del juego: se cierra con Alt+F4, y al cerrar se apunta «cierre».

const ReglasNoche := preload("res://cripta3d/una_noche/reglas_noche.gd")
const Numeros := preload("res://cripta3d/una_noche/numeros.gd")
const MundoNoche := preload("res://cripta3d/una_noche/mundo_noche.gd")
const SonidoNoche := preload("res://cripta3d/una_noche/sonido_noche.gd")
const Records := preload("res://cripta3d/una_noche/records.gd")
const MejorasNoche := preload("res://cripta3d/una_noche/mejoras_noche.gd")
const LibroNoche := preload("res://cripta3d/una_noche/libro_noche.gd")
const Progreso := preload("res://cripta3d/una_noche/progreso.gd")

## LAS PISTAS: una cosa nueva cada vez, solo en las primeras noches de cada uno.
const PISTA_CARGA := "LOS RAÍLES CARGAN LA CAMPANA"
## La de ARMADA, si la tocan todos los raíles. Si no, se escribe al enseñarla
## (`_texto_pista_armada`): esta parte y los que no valen.
const PISTA_ARMADA := "ARMADA · EL PRÓXIMO RAÍL QUE COMPLETES LA TOCA"
const PISTA_ARMADA_PARTE := "ARMADA · COMPLETA UN RAÍL Y LA TOCAS"
const PISTA_TOQUE := "EL TOQUE GASTA EL REPIQUE Y ALIMENTA LA VELA"
const PISTA_BOLA := "CADA BOLA PERDIDA QUEMA VELA"
## Tras `SAQUE_QUIETO` s con la bola esperando en el carril sin cargar el lanzador.
const PISTA_LANZAR := "MANTÉN ESPACIO PARA LANZAR LA BOLA"
## Tras el primer toque que enciende un ánima (detrás de la del toque).
const PISTA_ANIMA := "CADA LLAMA AZUL ES UN ÁNIMA · CON SEIS SE CUMPLE UNA HORA"
## Este sale en todas las noches, la primera vez que se cumple la hora de antes del alba.
const AVISO_ALBA := "SI CUMPLES LA PRÓXIMA HORA, AMANECE"
## Lo que pasa, como mínimo, entre dos pistas (s).
const ENTRE_PISTAS := 4.0
## Lo que la bola espera en el carril antes de la pista de lanzar (s).
const SAQUE_QUIETO := 3.0
## LA GUÍA (`[ayuda] pistas_guia`). Lo que pasa, como mínimo, desde la pista de antes (s); lo que se
## espera, con una mejora encendida y la bola abajo, para decir otra vez cómo se coge (s de juego); y
## lo que aguanta en la cola cada una (s): las que no están no caducan, se vuelven a mirar.
const GUIA_AIRE := 7.0
const GUIA_OFERTA_OTRA := 15.0
const GUIA_CADUCA := {"toque": 4.0, "bola": 12.0, "animas": 25.0, "hora": 25.0, "cera": 25.0}
## Por qué orden salen si esperan varias.
const GUIA_ORDEN := ["oferta", "lista", "hora", "toque", "bola", "repique", "carga", "animas", "oferta_otra", "escalinata", "cera"]
## Lo que el pie de la campana sigue nombrando el raíl después de salir de él (s).
const PIE_RAIL_DURA := 1.5
## Dónde empiezan los destellos de la vela («+N s», «−N s»), en el lienzo: x, lo
## que se apartan a la derecha de la llama; y, el aire entre lo más bajo del texto
## (lo que baja la letra y su halo) y el borde de arriba de la caja del candelero.
## El punto no se mueve con la vela: pegados a la llama, con la vela a media altura
## caían encima de la esquila y, más baja, encima de su horca.
const DESTELLOS_SOBRE_LA_CAJA := Vector2(16.0, 3.0)
## Cada cuánto suena la vela baja (s).
const CADA_VELA_BAJA := 5.0
## Las ánimas del candelero.
const ANIMAS := 6
## Las vistas de la C en las que el candelero no tiene sitio (tapa la mesa o se
## sale): en ellas, mientras se juega y en la pausa, la vela va en el panel plano,
## como con `vela_2d`.
const VISTAS_SIN_SITIO := ["RASANTE", "CORO", "PLAZA"]
## Los raíles que no se completan apuntando: el saque y los dos que bajan solos.
const NO_SE_APUNTAN := ["lanzadera", "sumidero_izq", "sumidero_der"]
## La mesa de cripta (`[sonido] mesa_cripta`): qué suena al tumbar una diana de cada banco,
## y la raya que separa la goma de la izquierda de la de la derecha (sus 70 ms van aparte).
const PIEZA_DE_BANCO := {"targets": "lapida", "escudos": "escudo", "exvotos": "exvoto"}
const MITAD_MESA_X := 200.0
## Las teclas de la ayuda (H). La columna de la tecla es estrecha (46 del lienzo):
## lo que no cabe en ella va a la de la derecha. La F12 la pone el marcador.
const TECLAS_NOCHE := [["A / D", "PALAS (O LAS FLECHAS)"], ["ESPACIO", "LANZAR, MANTENIDO"],
	["P o ESC", "PAUSA"], ["C", "CÁMARA"], ["G", "CALIDAD DE LOS GRÁFICOS"],
	["H", "AYUDA"], ["ALT + F4", "SALIR"]]
const ORDINALES := ["primera", "segunda", "tercera", "cuarta", "quinta", "sexta",
	"séptima", "octava", "novena", "décima"]
const PIE_ERROR := "Corrige el fichero de números y vuelve a elegir quién juega."
## El pie de la portada con error cuando el juego lee la COPIA que saca
## `VER_EL_ALBA.bat` (`COPIA_DEL_ALBA`): corregir y volver a elegir no sirve, porque
## la copia no cambia; hay que cerrar y volver a abrir el acceso.
const PIE_ERROR_COPIA := "Corrige numeros.cfg, cierra el juego (Alt + F4) y vuelve a abrir el acceso."
const COPIA_DEL_ALBA := "numeros_alba_de_prueba.cfg"
const OPCIONES_FIN := [["ENTER", "OTRA NOCHE"], ["ESC", "PORTADA"]]
## El pie del cartel de fin cuando, al pedir otra noche, se queda enseñando un error
## del fichero de números en vez de empezarla (`_fin_con_error`).
const PIE_ERROR_FIN := "Corrige el fichero de números y pulsa ENTER."
## El párrafo del error cuando se sigue jugando con los últimos números buenos: el
## mismo en la portada y en el cartel de fin.
const ERROR_CON_BUENOS := "El fichero de números tiene un error y se juega con los últimos buenos: %s"
const INSTRUCCIONES :="A y D (o las flechas) mueven las palas. ESPACIO, mantenido, lanza la bola. P es la pausa. Para salir: Alt + F4."
## EL TEXTO DE LA PORTADA, lo primero del cartel. Vive en `portada.txt` (una línea,
## un párrafo; `{hora}` se cambia por «primera», «cuarta»…). Si el fichero falta, está
## vacío o no se puede leer, sale esta frase, que es la de serie del fichero.
const RUTA_PORTADA := "res://cripta3d/una_noche/portada.txt"
const PORTADA_DE_SERIE := "Mete la bola por los raíles. Cada campanada da vela. A la {hora} hora, amanece."
## Lo más que sale del fichero: tres párrafos, y cada uno de hasta `PORTADA_LETRAS`
## letras (el cartel parte los renglones a 470 px, unas 65 letras cada uno: tres
## renglones). Lo que pase se recorta con «…» para que el cartel no se salga.
const PORTADA_LINEAS := 3
const PORTADA_LETRAS := 180
## LO QUE SE LEE JUNTO A LA VELA (`[mejoras] letrero` y `se_nota`). Lo que se queda a la
## vista el letrero de la mejora que se acaba de coger, y el «+12 s» o «NO CABE MÁS VELA» (s).
const LETRERO_DURA := 5.0
const AVISO_VELA_DURA := 1.8
## Lo ancho que puede ser el letrero (en el lienzo) y el aire que deja con la caja del
## candelero: cabe entre el borde de la pantalla y la mesa.
const LETRERO_ANCHO := 186.0
const LETRERO_AIRE := 5.0
## Hasta dónde llega por la derecha un aviso de la vela: más allá empieza la mesa.
const AVISO_VELA_HASTA := 236.0
const AVISO_VELA_DESDE := 82.0
const NO_CABE := "NO CABE MÁS VELA"
## EL PABILO (`[mejoras] se_nota`): mientras guarda la vela, quieto junto a ella. Al volver a
## arder aguanta `GUARDA_COLA` s y se funde: así no parpadea con dos raíles seguidos. (Decía «LA
## VELA NO ARDE», y a los lectores del segundo examen les sonaba a «se ha apagado».)
const NO_ARDE := "NO SE GASTA VELA"
const NO_ARDE_CUERPO := 16
const GUARDA_SALE := 0.12
const GUARDA_COLA := 0.3
const GUARDA_FUNDE := 0.25
## Lo que suben los avisos y los destellos que nacen con ese texto debajo.
const AVISOS_ALZA := 36.0
## Lo que sube un aviso antes de irse y, con lo que despierta la cera, lo que deja libre por arriba.
const AVISO_SUBE := 20.0
const AVISO_BORDE := 2.0
## AL PERDER LA BOLA, encima del número del repique: qué parte se ha ido (`[sala] derrame_visible`;
## la dice `_cuanto_se_va`, como en la pausa) o que el cuenco lo ha salvado (`[mejoras] se_nota`),
## y lo que se queda (s). Sin la cifra: «−5.561» encima de «5.561» (queda la otra mitad) no lo
## entendió ningún lector del segundo examen.
const BOLA_PERDIDA := "BOLA PERDIDA: SE VA %s"
## Lo mismo con `[ayuda] mas_claro`, por lo que dice `_cuanto_se_va`.
const PIERDES := {"la mitad": "PIERDES MEDIO REPIQUE", "todo": "PIERDES TODO EL REPIQUE",
	"una parte": "PIERDES PARTE DEL REPIQUE"}
const CUENCO_GUARDA := "EL CUENCO GUARDA TU REPIQUE"
const PERDIDA_DURA := 3.0
## LA PAUSA QUE EXPLICA (`[ayuda] pausa_explica`): qué toca ahora, en una frase.
const TOCA_LISTA := "LA CAMPANA ESTÁ LISTA: ENTRA POR UNA FLECHA QUE ARDE"
## La misma con `[sala] bocas_arden` en false: ahí corren todas las flechas.
const TOCA_LISTA_SIN_ARDER := "LA CAMPANA ESTÁ LISTA: COMPLETA UN RAÍL DE LOS QUE LA TOCAN"
const TOCA_OFERTA := "HAY UNA MEJORA ENCENDIDA: COMPLETA UNO DE LOS SITIOS CON LUZ"
const TOCA_OFERTA_UNA := "HAY UNA MEJORA ENCENDIDA: COMPLETA EL SITIO CON LUZ"
## Las mismas con el ÁBSIDE encendido: arriba hay otras luces, ámbar, y la mejora no está en ellas.
const TOCA_OFERTA_ABAJO := "HAY UNA MEJORA ENCENDIDA ABAJO: COMPLETA UNO DE LOS SITIOS CON LUZ DE COLOR"
const TOCA_OFERTA_UNA_ABAJO := "HAY UNA MEJORA ENCENDIDA ABAJO: COMPLETA EL SITIO CON LUZ DE COLOR"
const TOCA_LLENA := "LA CAMPANA ESTÁ LLENA: COMPLETA UN RAÍL Y QUEDARÁ LISTA"
const TOCA_CARGAR := "LLENA LA CAMPANA METIENDO LA BOLA POR LOS RAÍLES"
## Mientras suena no se llena: entrar por un raíl no le hace nada.
const TOCA_SONANDO := "LA CAMPANA ESTÁ SONANDO: CUANDO CALLE, LLÉNALA POR LOS RAÍLES"
## EL CARTEL CORTO al dejar la noche (`[fin] cuenta_mejoras`).
const TITULO_DEJADA := "NOCHE A MEDIAS"
const DEJADA_NO_CUENTA := "Como la dejas a medias, no cuenta para tu mejor noche."
## EL LIBRO (`[libro] encendido`). El aviso grande de la misión cumplida, junto a la vela, y
## lo que se queda (s).
const MISION_CUMPLIDA := "MISIÓN CUMPLIDA"
const LOGRO_DURA := 4.5
const LOGRO_CUERPO := 20
## El párrafo de cuando `misiones.cfg` está mal escrito, en la portada y en el del final.
const ERROR_MISIONES := "El fichero de las misiones tiene un error y se juega sin ellas: %s"
## Con los dos ficheros mal, los dos avisos en uno (lleva el error de los números): enteros no
## caben. El de las misiones sale entero cuando se arreglan los números.
const ERROR_LOS_DOS := "Números y misiones tienen un error: se juega sin misiones y con los últimos números buenos: %s"
## Y sus pies. (Con solo las misiones mal no hay pie: el error ya dice qué corregir, y no cabe.)
const PIE_LOS_DOS := "Corrige los dos ficheros y vuelve a elegir quién juega."
const PIE_LOS_DOS_FIN := "Corrige los dos ficheros y pulsa ENTER."
## Qué es la cera, detrás de la de esta noche: hasta `CERA_SE_EXPLICA` de cera en total (después
## la sala enciende también cirios, y ya se sabe). Con un error en el cartel no va, ni si no cabe.
const CERA_QUE_ES := " La cera no se gasta: cada una es una vela que se queda encendida en la sala."
const CERA_SE_EXPLICA := 40
## La mejora que da la misión cumplida; con `misiones.cfg` mal, la próxima noche puede que no
## esté, y solo se dice que se ha ganado.
const TE_ESPERA := "La próxima noche te espera la "
const HAS_GANADO := "Has ganado la "
## LO QUE DESPIERTA LA CERA (`[libro] despertares`): el letrero de junto a la vela al empezar (sale
## todas las noches con algo despierto: por eso no dice «ha despertado», que es cosa del final), y
## los avisos de los dos que actúan jugando. El segundo lleva delante los segundos que han entrado.
const LETRERO_CERA := "ESTA NOCHE, POR TU CERA"
const CAMPANADA_DOBLE := "CAMPANADA DOBLE"
const POR_TU_CERA := "%s POR TU CERA"
## Los mismos para el INVITADO: su cera es la de todos los invitados, no la de quien juega.
const LETRERO_CERA_INVITADO := "ESTA NOCHE, POR LA CERA"
const POR_LA_CERA := "%s POR LA CERA"
## Lo que cuenta cada clase de misión, de una y de varias («te faltó 1 campanada»).
const DE_QUE := {"campanadas_en": ["campanada", "campanadas"],
	"campanadas_sin_perder": ["campanada", "campanadas"], "filas_en": ["fila", "filas"],
	"braseros_seguidos": ["brasero", "braseros"], "hora_antes": ["hora", "horas"],
	"horas": ["hora", "horas"], "railes_en": ["raíl", "raíles"], "mejoras": ["mejora", "mejoras"]}

var _reglas: ReglasNoche = ReglasNoche.new()
var _num: Numeros = Numeros.new()
var _mundo_n: MundoNoche = null
var _son: SonidoNoche = null

# --- opciones
var _ruta_numeros := Numeros.RUTA_POR_DEFECTO
var _ruta_portada := RUTA_PORTADA
var _tope_noche := 0.0
var _sin_pausa_foco := false

# --- lo que sale del fichero de números y no son reglas de la noche
var _error_cfg := ""
var _baja := 20.0
var _fin_apagado := 1.0
var _fin_espera := 0.5
var _pistas_noches := 3
## `[ayuda] pistas_campana`: las cinco pistas de la campana. `false`: solo salen la de
## lanzar y el aviso del alba.
var _pistas_campana := false
## `[ayuda] pistas_guia`, la guía de las primeras noches, en lugar de esas cinco; y `mas_claro`, las
## frases y las luces corregidas.
var _pistas_guia := false
var _mas_claro := false
## `[pantalla] letrero_campana` y `segundos_vela`: el bloque «CAMPANA MAYOR» y los
## «+N s» / «−N s» de la vela.
var _letrero_campana := false
var _segundos_vela := false
var _vela_2d := false
## Lo que se lee de las mejoras (22-dic), apagado de serie: `[mejoras] letrero` y
## `se_nota`, `[ayuda] pausa_explica` y `[fin] cuenta_mejoras`.
var _letrero_mejoras := 0
var _se_nota := false
var _pausa_explica := false
var _cuenta_mejoras := false
## Lo que hay escrito junto a la vela: el letrero de la última mejora cogida ({} ninguno;
## {nombre, renglones, color, t}) y los avisos de lo que ha dado una fila ({texto, color, t}).
## `_junto_vela` es el papel en que se pintan; no se crea hasta que hace falta.
var _letrero: Dictionary = {}
var _avisos_vela: Array[Dictionary] = []
var _junto_vela: Control = null
## `[sala] derrame_visible`, y lo que se lee encima del repique al perder la bola ({} nada;
## {texto, color, t}).
var _derrame_visible := false
var _perdida: Dictionary = {}
## «NO SE GASTA VELA» (`NO_ARDE`): cuánto se ve (0 nada), lo que le queda de cola (s) y lo que va por encima
## del sitio de los avisos si al salir ya había alguno; y lo que suben los que nacen con él puesto.
var _guarda_a := 0.0
var _guarda_cola := 0.0
var _guarda_hueco := 0.0
var _alza := 0.0
## Mientras haya algo de eso a la vista, el sitio de los avisos no se mueve aunque el letrero se vaya.
var _guarda_base := Vector2.ZERO
## EL LIBRO: `[libro] linea`; lo que traía de otras noches quien juega (`Progreso.de`), leído
## al empezar la noche; la misión recién cumplida, en grande ({} ninguna; {nombre, renglones,
## color, t}); y si la sala tiene puesta la cera de alguien.
var _libro_linea := true
var _libro_lleva: Dictionary = {}
var _logro: Dictionary = {}
var _cera_puesta := false
## La misión de junto a la vela, montada una vez por fotograma (`_letrero_a_la_vista`), y sus
## renglones, que solo se parten otra vez si cambia el texto.
var _mision_letrero: Dictionary = {}
var _mision_al_dia := false
var _mision_texto := ""
var _mision_renglones := PackedStringArray()
## Se está dejando la noche desde la pausa y toca el cartel corto antes de la portada.
var _dejando := false
## El texto de la portada, ya leído de `portada.txt` (sin las notas ni las líneas en
## blanco, con `{hora}` todavía sin cambiar). Nunca vacío: si el fichero no vale,
## lleva la frase de serie.
var _portada: PackedStringArray = PackedStringArray([PORTADA_DE_SERIE])
## La huella de los números con los que se abrió el fichero que se está grabando.
var _huella_sesion := ""
## El error del fichero de números que enseña el último cartel de portada o de fin
## que se ha pintado ("" si no enseñaba ninguno); durante la noche y en la pausa
## conserva ese valor, y se olvida ("") cada vez que el fichero se lee BIEN
## (`_releer`). Quien afina números cambia el fichero con el juego abierto,
## y si lo deja mal escrito se sigue con los últimos buenos: antes de empezar una
## noche se relee, y un error que el cartel NO está enseñando no la deja empezar (se
## jugaría creyendo que vale el número nuevo); se enseña. Si el cartel ya lo
## enseñaba, quien juega lo ha leído, y se empieza. Pero leído lo está solo mientras
## el fichero siga mal: si se arregla, se juega y vuelve a quedar mal con la misma
## errata (la coma decimal de siempre da el mismo texto), quien juega cree que lo
## arregló, y sin olvidarlo la portada lo daría por dicho y empezaría la noche con
## el aviso un fotograma en pantalla.
var _error_dicho := ""
## Lo mismo con `misiones.cfg` (solo con el libro encendido): su error ("" si está bien) y lo que
## el cartel de delante dice de él (`_dice_misiones`).
var _error_misiones := ""
var _misiones_dicho := ""
## LA ESPERA DEL AVISO. Un error del fichero solo está LEÍDO si ha estado a la vista,
## sin interrupción, `_fin_espera` segundos seguidos sin que se pulse ninguna tecla
## de empezar. Sin eso, quien aporrea ENTER en el cartel de fin (sus teclas no se
## admiten hasta pasada su espera, así que se aporrean), o quien pulsa ESC y la tecla
## de quien juega seguidas para cambiar de persona, empezaría la noche con el error
## un fotograma en pantalla, y jugaría la noche entera con los números viejos
## creyendo que vale el nuevo. Por eso el cartel que enseña un error todavía sin leer
## se traga las teclas de empezar hasta que pasan `_fin_espera` segundos sin pulsar
## ninguna, y cada una que se traga vuelve a abrir la espera entera: para empezar
## hay que dejar de pulsar un momento. La abren:
## - el cartel de fin y la portada al RETENER (una tecla de empezar con un error que
##   no enseñaban: `_seguir` y la rama de la portada en `_unhandled_key_input`);
## - la portada que enseña AL LLEGAR un error que el último cartel no enseñaba
##   (`_ir_a_quien`): el cartel de fin no relee el fichero, así que un error de
##   durante la noche sale por primera vez en la portada.
## Y la espera a medias de un cartel de fin que retuvo se la LLEVA la portada a la
## que se llega con ESC, si enseña el mismo error: el error sigue a la vista, y ESC
## no es tecla de empezar (`_espera_de_la_portada`). ESC y las teclas de mirar no
## esperan ni la reabren. Aquí, el estado del cartel que espera (QUIEN o FIN), o −1
## si no hay espera; la gasta la primera tecla de empezar que llega pasada la espera.
var _espera_en := -1
## Lo que ha pasado desde la última tecla de empezar en ese cartel, o desde que se
## abrió la espera (s).
var _t_espera := 0.0
## LA ESPERA AL LLEGAR A LA PORTADA (`[ayuda] espera_portada`, de serie 0 = no hay). La
## D es también la pala derecha: quien se sienta y prueba la pala empezaba una noche
## como DANIEL. La portada no hace caso a las teclas de empezar (D, F, O, ENTER) hasta
## que lleva `_espera_portada` segundos a la vista, contados desde que se llegó a ella
## (`_ir_a_quien`: al abrir, al acabar la noche, al dejarla) y SIN reabrirse con cada
## pulsación. Va en el mismo sitio que la espera del aviso (`_tecla_tragada`), y las
## dos a la vez: una tecla se traga si la traga cualquiera de las dos, así que manda la
## que acabe más tarde (no se suman ni se pisan). Una tecla tragada por esta también
## reabre la del aviso, si corre (la del aviso pide su rato sin pulsar). ESC, la P, las
## teclas de mirar y Alt + F4 no pasan por aquí. Sin manos, no espera.
var _espera_portada := 0.0
## Lo que lleva la portada a la vista desde que se llegó a ella (s).
var _t_portada := 0.0
## `[ayuda] mejores_de_ahora`: la portada cuenta solo las noches jugadas con la huella
## de los números de ahora (`_huellas_de_ahora`). false (de serie): todas, como antes.
var _mejores_de_ahora := false

# --- récords y pistas
var _records: Dictionary = {}
var _con_pistas := false
var _pistas_dadas: Dictionary = {}
var _pistas_cola: Array[String] = []
var _t_pista := 99.0
## La guía: las que ya han salido esta noche (id → true) y las que esperan turno (id → s que llevan);
## los segundos de juego, con la bola abajo, con una mejora encendida y sin haber cogido ninguna; si
## esta noche ya se ha completado la ESCALINATA; y si la vela no estaba llena al cumplir la última hora.
var _guia_dadas: Dictionary = {}
var _guia_cola: Dictionary = {}
var _guia_oferta_t := 0.0
## La última que ha salido y lo que decía: si deja de ser verdad mientras se lee, se quita.
var _guia_ahora := ""
var _guia_dice := ""
var _guia_subio := false
var _guia_hora_vela := false

# --- lo que se va mirando dentro de una noche
var _carga_antes := 0.0
var _armada_antes := false
var _hora_en_toque := false
var _t_baja := CADA_VELA_BAJA
var _t_en_saque := 0.0
## El raíl que nombra el pie de la campana ("" ninguno), si la bola sigue en él y
## lo que hace que salió.
var _rail_pie := ""
var _rail_dentro := false
var _rail_t := 0.0
## El raíl en que se ha tensado la soga (`[sonido] cripta`); "" ninguno.
var _soga_en := ""
## Con `--auto=` y sin `--registro=`: no se juega sola.
var _auto_sin_registro := false

# --- el reloj del fin: corre desde que se apaga la vela hasta que admite teclas
var _fin_corre := false
var _fin_cartel := false
var _t_fin := 0.0
var _fin_titulo := ""
var _fin_parrafos := PackedStringArray()
## Los párrafos del fin sin el del error, y el error que llevan detrás ("" ninguno):
## para volver a pintar el cartel con otro error sin que salgan dos.
var _fin_parrafos_noche := PackedStringArray()
var _fin_error := ""
var _fin_misiones := ""
## El párrafo del cartel que habla de la próxima noche: con las misiones mal escritas, se quita.
var _fin_proxima := ""
## El mismo sin nombrar las misiones (están en la portada), para cuando no cabe.
var _fin_proxima_corta := ""
## Lo que ha despertado la cera de esta noche (entero, y corto para cuando no cabe) o, si no ha
## despertado nada, la que falta para lo siguiente. "" los tres sin `[libro] despertares`.
var _fin_despierta := ""
var _fin_despierta_corta := ""
var _fin_falta := ""
## La que falta para lo siguiente, en la portada que se está enseñando ("" si no lo dice).
var _portada_falta := ""

func _init() -> void:
	_noche = _reglas

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--numeros="):
			_ruta_numeros = arg.trim_prefix("--numeros=")
		elif arg.begins_with("--tope-noche="):
			_tope_noche = maxf(float(arg.trim_prefix("--tope-noche=")), 0.0)
		elif arg == "--sin-pausa-foco":
			_sin_pausa_foco = true
	_ruta_portada = _ruta_portada_de(OS.get_cmdline_user_args())
	_auto_sin_registro = _falta_registro(OS.get_cmdline_user_args())
	if _auto_sin_registro:
		print("UNA NOCHE: en automático hace falta --registro=CARPETA (no se graba en las partidas de verdad)")
	# Antes de la escena de siempre: con --auto o --persona la primera noche se
	# prepara ahí dentro, y tiene que encontrar los números puestos.
	_releer()
	_aplicar_numeros()
	super._ready()
	get_window().title = "Cascabel 3D · UNA NOCHE"

## Sin manos (`--auto=`) y sin decir dónde grabar (`--registro=`), la prueba
## grabaría en la carpeta de las partidas de verdad: ahí no se juega solo.
func _falta_registro(args: PackedStringArray) -> bool:
	var auto := false
	var registro := false
	for arg in args:
		if arg.begins_with("--auto="):
			auto = true
		elif arg.begins_with("--registro=") and arg.trim_prefix("--registro=") != "":
			registro = true
	return auto and not registro

## La ruta del texto de la portada que piden las opciones (`--portada=RUTA`), o la de
## serie (`portada.txt`) si no piden ninguna o la piden vacía.
func _ruta_portada_de(args: PackedStringArray) -> String:
	var ruta := RUTA_PORTADA
	for arg in args:
		if arg.begins_with("--portada=") and arg.trim_prefix("--portada=") != "":
			ruta = arg.trim_prefix("--portada=")
	return ruta

## El sitio de los dones (etapa 2): se llama en cada hora cumplida.
func _al_cumplir_hora(_n: int) -> void:
	pass

# ---------------------------------------------------------------- los números

## Relee el fichero. Si falla, se queda con los últimos números buenos y guarda
## el error para el pie del próximo cartel. Si sale BIEN, olvida el error que
## enseñaba el último cartel (`_error_dicho`): quien lo arregló cree que ya vale, y
## si más tarde vuelve a quedar mal, aunque sea con la misma errata letra a letra, es
## un error nuevo que tiene que estar a la vista su espera antes de empezar. Solo la
## lectura buena lo olvida: si lo olvidara también la que falla, cada tecla volvería
## a encontrar el error sin decir, y nadie podría empezar a sabiendas.
func _releer() -> bool:
	_leer_portada()
	var ok := _num.leer(_ruta_numeros)
	_error_cfg = "" if ok else _num.error
	if ok:
		_error_dicho = ""
	_leer_misiones()
	return ok

## Lee `misiones.cfg` para saber si está bien escrito, con el libro encendido (si no, ni lo
## abre). No toca el libro de la noche, que lo pone `_aplicar_numeros`. Devuelve lo leído, o
## null. Como con los números, solo la lectura buena olvida el error dicho.
func _leer_misiones() -> LibroNoche:
	var l: LibroNoche = null
	_error_misiones = ""
	if _hay_numeros() and bool(_num.dame("libro", "encendido", false)):
		l = LibroNoche.new()
		l.leer_misiones(_reglas.ruta_misiones)
		_error_misiones = l.error
	if _error_misiones == "":
		_misiones_dicho = ""
	return l

## Lo que un cartel dice del error de las misiones: entero o, si también tiene que decir el de
## los números, el aviso de los dos. "" si están bien.
func _dice_misiones() -> String:
	if _error_misiones == "":
		return ""
	return ERROR_LOS_DOS if _error_cfg != "" else ERROR_MISIONES % _error_misiones

## El pie de la portada con un error del fichero de números: con la copia de
## `VER_EL_ALBA.bat`, lo que sí funciona; con cualquier otro fichero, el de siempre.
func _pie_error() -> String:
	if _ruta_numeros.replace("\\", "/").get_file() == COPIA_DEL_ALBA:
		return PIE_ERROR_COPIA
	return PIE_ERROR if _error_misiones == "" else PIE_LOS_DOS

func _hay_numeros() -> bool:
	return not _num.valores.is_empty()

## Lee el texto de la portada (se llama cada vez que se relee `numeros.cfg`): una
## línea útil por párrafo, sin las notas (las que empiezan por «;») ni las líneas en
## blanco, hasta `PORTADA_LINEAS`. Si el fichero falta, está vacío o no se puede leer,
## se queda con la frase de serie: la portada nunca va sin texto.
func _leer_portada() -> void:
	var lineas := PackedStringArray()
	if _ruta_portada != "" and FileAccess.file_exists(_ruta_portada):
		var fa := FileAccess.open(_ruta_portada, FileAccess.READ)
		if fa != null:
			# Sin la marca que el Bloc de notas pone delante al guardar en UTF-8.
			var texto := fa.get_as_text().trim_prefix(char(0xFEFF))
			fa.close()
			for l in texto.split("\n"):
				var t := l.strip_edges()
				if t == "" or t.begins_with(";"):
					continue
				lineas.append(t)
				if lineas.size() >= PORTADA_LINEAS:
					break
	if lineas.is_empty():
		lineas.append(PORTADA_DE_SERIE)
	_portada = lineas

## Los párrafos de arriba de la portada: las líneas de `portada.txt` con la hora del
## alba en su sitio (`{hora}`), cada una recortada con «…» si pasa de `PORTADA_LETRAS`.
func _portada_parrafos(horas_alba: int) -> PackedStringArray:
	var salida := PackedStringArray()
	for l in _portada:
		var t := l.replace("{hora}", _ordinal(horas_alba))
		if t.length() > PORTADA_LETRAS:
			t = t.substr(0, PORTADA_LETRAS - 1).strip_edges() + "…"
		salida.append(t)
	return salida

## ¿Hay que enseñar el error del fichero (el de números o el de las misiones) antes de
## empezar la noche? Sí si lo hay y el cartel de delante no lo está enseñando (enseña
## otro, o ninguno). Sin manos, nunca: una noche automática no puede quedarse esperando
## una tecla.
func _error_por_decir() -> bool:
	return not _automatico and ((_error_cfg != "" and _error_cfg != _error_dicho)
		or (_error_misiones != "" and _dice_misiones() != _misiones_dicho))

## Abre, o vuelve a abrir entera, la espera del cartel de delante, que acaba de
## retener (`_espera_en`).
func _abrir_espera() -> void:
	_espera_en = _estado
	_t_espera = 0.0

## LA ESPERA DE LA PORTADA AL LLEGAR: lo que lleva ya esperado (s), o −1 si no espera.
## Se mira con el fichero recién releído y ANTES de pintar la portada, porque
## `_mostrar_portada` apunta su error como dicho y después todo parecería leído.
## - Un error que el último cartel no enseñaba: la espera entera (0). Es la primera
##   vez que se ve (el cartel de fin no relee: el fichero se estropeó durante la
##   noche), y quien venía de pulsar ESC no lo ha leído.
## - El MISMO error que enseñaba el cartel de antes: si ese cartel estaba esperando
##   (`espera_antes`) y su espera no había pasado (`t_antes`), sigue donde iba. Sin
##   eso, ESC en mitad de la espera de un cartel de fin retenido y la D enseguida
##   empezarían con el error unos fotogramas a la vista.
## - Nada más espera: sin error; sin números buenos (no se puede empezar nada); sin
##   manos; con `[fin] espera` a 0; ni con un error ya leído (su espera pasó, o el
##   cartel de fin nació con él y no admitió ninguna tecla hasta pasada la suya).
##   Leído dura mientras el fichero siga mal: una lectura buena lo olvida
##   (`_releer`), y si el mismo error vuelve después, aquí sale sin decir y la
##   portada espera entera.
func _espera_de_la_portada(espera_antes: int, t_antes: float) -> float:
	if _automatico or _fin_espera <= 0.0 or not _hay_numeros() \
			or (_error_cfg == "" and _error_misiones == ""):
		return -1.0
	if _error_por_decir():
		return 0.0
	if espera_antes >= 0 and t_antes + 1.0e-4 < _fin_espera:
		return t_antes
	return -1.0

## ¿Se traga esta tecla de empezar? Sí si el cartel de delante es el que espera y no
## ha pasado su espera desde la última: entonces no hace NADA (ni relee el fichero,
## ni repinta el cartel, ni toca la grabación) más que volver a abrir la espera
## entera. La primera que llega pasada la espera la gasta y sigue su camino de
## siempre. La diezmilésima de segundo de margen es para que la suma de los `delta`
## no deje fuera, por redondeo, la pulsación que llega justo al acabarse la espera.
func _tecla_tragada() -> bool:
	if _espera_en != _estado:
		return false
	if _t_espera + 1.0e-4 < _fin_espera:
		_t_espera = 0.0
		return true
	_espera_en = -1
	return false

## ¿La portada acaba de salir y todavía no hace caso a las teclas de empezar?
## (`[ayuda] espera_portada`.) No cambia nada: solo mira. Con 0, nunca; sin manos,
## nunca. El mismo margen de redondeo que `_tecla_tragada`.
func _portada_recien_llegada() -> bool:
	return not _automatico and _estado == Estado.QUIEN and _espera_portada > 0.0 \
		and _t_portada + 1.0e-4 < _espera_portada

## Las huellas de las noches que cuentan para las mejores de la portada con
## `[ayuda] mejores_de_ahora`: la de los números de ahora con esa línea en false Y en
## true (encenderla o apagarla cambia la huella, y no por eso son otros números).
## Vacía si está apagada o no hay números buenos: entonces `Records.leer` es el de antes.
func _huellas_de_ahora() -> PackedStringArray:
	if not _mejores_de_ahora or not _hay_numeros():
		return PackedStringArray()
	return PackedStringArray([_num.huella_con({"ayuda.mejores_de_ahora": false}),
		_num.huella_con({"ayuda.mejores_de_ahora": true})])

## Las mejores noches de las grabaciones (`records.gd`), con las huellas de ahora si
## `[ayuda] mejores_de_ahora` está encendida.
func _leer_records() -> Dictionary:
	return Records.leer(_dir_registro, _huellas_de_ahora())

## Los párrafos `p` con el del error detrás, si lo hay: lo que se dice de las misiones
## (`misiones`, ya en su frase), el error de los números (`error`) o los dos en uno. Con algún
## error no se explica la cera (no cabe), y con el de las misiones se quita lo que se decía de
## la próxima noche, y la mejora ganada ya no «espera»: ya no es verdad. Tampoco lo que despierta la
## cera: sin libro no despierta nada. Una copia: los de la noche se guardan aparte sin tocar.
func _con_error(p: PackedStringArray, misiones: String, error: String) -> PackedStringArray:
	if misiones == "" and error == "":
		return p.duplicate()
	var salida := PackedStringArray()
	for parrafo in p:
		if misiones != "" and parrafo != "" and (parrafo == _fin_despierta or parrafo == _fin_falta):
			continue
		if misiones == "" or parrafo != _fin_proxima:
			var dicho := parrafo.trim_suffix(CERA_QUE_ES)
			salida.append(dicho if misiones == "" else dicho.replace(TE_ESPERA, HAS_GANADO))
	if error == "":
		salida.append(misiones)
	else:
		salida.append((ERROR_CON_BUENOS if misiones == "" else ERROR_LOS_DOS) % error)
	return salida

## Lo que mide de alto un cartel, contado como `PantallaPrueba._dibujar_cartel`.
func _alto_cartel(titulo: String, parrafos: PackedStringArray, opciones: Array, pie: String) -> float:
	var v := _vista
	var alto := 2.0 * v.RELLENO - 3.0 + 26.0 * float(v._renglones(v._letra_titulo, v.TITULO, titulo, v.ANCHO_TEXTO).size())
	for p in parrafos:
		alto += v.RENGLON * float(v._renglones(v._letra_texto, v.MED, p, v.ANCHO_TEXTO).size()) + 7.0
	var tecla := 0.0
	for op: Array in opciones:
		tecla = maxf(tecla, v._ancho(v._letra_nombre, v.PEQ + 1, op[0]))
	var ancho := v.ANCHO_TEXTO - maxf(tecla + 14.0, 24.0) - 12.0
	alto += 14.0 if not opciones.is_empty() else 0.0
	for op: Array in opciones:
		var partes := str(op[1]).split(" — ", true, 1)
		alto += 18.0 * float(v._renglones(v._letra_nombre, v.MED, partes[0], ancho).size()) + 9.0
		if partes.size() > 1:
			alto += v.RENGLON_DESC * float(v._renglones(v._letra_texto, v.DESC, partes[1], ancho).size())
	return alto + (22.0 if pie != "" else 0.0)

func _cabe(titulo: String, parrafos: PackedStringArray, opciones: Array, pie: String) -> bool:
	return _alto_cartel(titulo, parrafos, opciones, pie) <= _vista.size.y - 12.0

## Los párrafos de un cartel del final, quitando lo que haga falta para que quepa entero: primero
## qué es la cera, después los nombres de las misiones de la próxima noche, después la cera que
## falta para lo siguiente y, lo último, qué ha despertado: queda cuántas cosas y, si ni así (con un
## error largo de los números), nada. Así lo de la cera nunca saca del cartel lo de siempre. Nada a medias.
func _fin_que_quepa(titulo: String, parrafos: PackedStringArray, opciones: Array, pie: String) -> PackedStringArray:
	var p := parrafos.duplicate()
	for paso in 5:
		if _cabe(titulo, p, opciones, pie):
			break
		if paso == 2 or paso == 4:
			# (Fuera del bucle de abajo: al quitar uno, sus índices ya no valen.)
			var fuera := _fin_falta if paso == 2 else _fin_despierta_corta
			var k := p.find(fuera) if fuera != "" else -1
			if k >= 0:
				p.remove_at(k)
			continue
		for i in p.size():
			if paso == 0:
				p[i] = p[i].trim_suffix(CERA_QUE_ES)
			elif paso == 1 and _fin_proxima != "" and p[i] == _fin_proxima:
				p[i] = _fin_proxima_corta
			elif paso == 3 and _fin_despierta != "" and p[i] == _fin_despierta:
				p[i] = _fin_despierta_corta
	return p

## Pasa los últimos números buenos a las reglas, a la sala, al sonido y a la
## escena. Sin números buenos no hace nada.
func _aplicar_numeros() -> void:
	if not _hay_numeros():
		return
	_reglas.aplicar(_num)
	_conectar_mejoras()
	_conectar_libro()
	_k = float(_num.dame("horas", "subida", _k))
	_baja = float(_num.dame("vela", "baja", _baja))
	_fin_apagado = float(_num.dame("fin", "apagado", _fin_apagado))
	_fin_espera = float(_num.dame("fin", "espera", _fin_espera))
	_pistas_noches = int(_num.dame("ayuda", "pistas_noches", _pistas_noches))
	_pistas_campana = bool(_num.dame("ayuda", "pistas_campana", _pistas_campana))
	_pistas_guia = bool(_num.dame("ayuda", "pistas_guia", false))
	_vela_2d = bool(_num.dame("ayuda", "vela_2d", _vela_2d))
	_espera_portada = float(_num.dame("ayuda", "espera_portada", _espera_portada))
	_mejores_de_ahora = bool(_num.dame("ayuda", "mejores_de_ahora", _mejores_de_ahora))
	_letrero_campana = bool(_num.dame("pantalla", "letrero_campana", _letrero_campana))
	_segundos_vela = bool(_num.dame("pantalla", "segundos_vela", _segundos_vela))
	_letrero_mejoras = int(_num.dame("mejoras", "letrero", _letrero_mejoras))
	_se_nota = bool(_num.dame("mejoras", "se_nota", _se_nota))
	_pausa_explica = bool(_num.dame("ayuda", "pausa_explica", _pausa_explica))
	_mas_claro = bool(_num.dame("ayuda", "mas_claro", false))
	_derrame_visible = bool(_num.dame("sala", "derrame_visible", _derrame_visible))
	_cuenta_mejoras = bool(_num.dame("fin", "cuenta_mejoras", _cuenta_mejoras))
	_libro_linea = bool(_num.dame("libro", "linea", _libro_linea))
	if marcador != null:
		marcador.con_campana = _letrero_campana
	if _mundo_n != null:
		_mundo_n.umbral_baja = _baja
	if _son != null:
		_son.toque_mediano_s = float(_num.dame("sonido", "toque_mediano_s", _son.toque_mediano_s))
		_son.toque_grande_s = float(_num.dame("sonido", "toque_grande_s", _son.toque_grande_s))
		_son.campanas_db = float(_num.dame("sonido", "campanas_db", _son.campanas_db))
		_son.esquila_db = float(_num.dame("sonido", "esquila_db", _son.esquila_db))
		_son.vela_db = float(_num.dame("sonido", "vela_db", _son.vela_db))
		# Lo de cripta (paso 2, la campana). Con `cripta` en false, como el 7-dic.
		_son.cripta = bool(_num.dame("sonido", "cripta", _son.cripta))
		_son.llamada_cada_s = float(_num.dame("sonido", "llamada_cada_s", _son.llamada_cada_s))
		_son.llamada_db = float(_num.dame("sonido", "llamada_db", _son.llamada_db))
		_son.llamada_arriba = bool(_num.dame("sonido", "llamada_arriba", _son.llamada_arriba))
		_son.latido_en_saque = bool(_num.dame("sonido", "latido_en_saque", _son.latido_en_saque))
		_son.ensena_db = float(_num.dame("sonido", "ensena_db", _son.ensena_db))
		_son.agache_db = float(_num.dame("sonido", "agache_db", _son.agache_db))
		# Lo de la mesa (paso 4). Con `mesa_cripta` en false, los golpes como el 7-dic.
		_son.mesa_cripta = bool(_num.dame("sonido", "mesa_cripta", _son.mesa_cripta))
		_son.braseros_afinados = bool(_num.dame("sonido", "braseros_afinados", _son.braseros_afinados))
		_son.mesa_db = float(_num.dame("sonido", "mesa_db", _son.mesa_db))
		_son.pala_db = float(_num.dame("sonido", "pala_db", _son.pala_db))
		_son.sala_db = float(_num.dame("sonido", "sala_db", _son.sala_db))
		_son.tope_rafaga = int(_num.dame("sonido", "tope_rafaga", _son.tope_rafaga))
		# Las cinco opciones del 17-dic, en false de serie (el sonido de antes).
		_son.agache_hora = bool(_num.dame("sonido", "agache_hora", _son.agache_hora))
		_son.aire_calla_al_final = bool(_num.dame("sonido", "aire_calla_al_final", _son.aire_calla_al_final))
		_son.primera_bola_suena = bool(_num.dame("sonido", "primera_bola_suena", _son.primera_bola_suena))
		_son.dianas_sueltas = bool(_num.dame("sonido", "dianas_sueltas", _son.dianas_sueltas))
		_son.campanada_por_valor = bool(_num.dame("sonido", "campanada_por_valor", _son.campanada_por_valor))
		# Los sonidos de las mejoras (22-dic). En false de serie: no hacen nada.
		_son.mejoras_db = float(_num.dame("sonido", "mejoras_db", _son.mejoras_db))
		_son.mejoras_suena = bool(_num.dame("sonido", "mejoras", _son.mejoras_suena))

# ------------------------------------------------------- la escena de siempre

func _titulo_mesa() -> String:
	return "UNA NOCHE"

func _nuevo_mundo() -> MundoCripta:
	_mundo_n = MundoNoche.new()
	_mundo_n.noche = _noche
	_mundo_n.umbral_baja = _baja
	_mundo_n.enchufar_noche(_noche, _num)
	return _mundo_n

## Aquí la escena de siempre ya ha montado su sonido, su marcador y su mundo, y la
## noche todavía no ha empezado: es donde la demo se instala.
func _conectar_prueba() -> void:
	var nuevo := SonidoNoche.new()
	nuevo.mudo = true
	if sonido != null:
		var padre := sonido.get_parent()
		if padre != null:
			padre.remove_child(sonido)
		sonido.queue_free()
	add_child(nuevo)
	sonido = nuevo
	_son = nuevo
	_aplicar_numeros()
	if marcador != null:
		marcador.con_caza = false
		marcador.pie_puntos = "REPIQUE"
		marcador.sello_pie = "UNA NOCHE"
		# El sello y las teclas de al empezar caían encima del candelero, y la
		# portada ya dice el nombre y las teclas. Las cuentas de la ayuda (H) son
		# las de la mesa de siempre, que aquí no cuentan nada.
		marcador.con_sello = false
		marcador.con_teclas = false
		marcador.con_cuentas = false
		marcador.con_campana = _letrero_campana
	super._conectar_prueba()
	# Después de la prueba: en cada suceso habla ella primero y la demo después.
	_noche.campana_cambiada.connect(_al_cambiar_campana)
	_noche.vela_encendida.connect(func() -> void:
		if _es_noche():
			if _mundo_n != null:
				_mundo_n.encender()
			sonido.reproducir("vela_enciende"))
	_noche.vela_golpe.connect(func(cambio: float) -> void:
		if _es_noche() and cambio < 0.0:
			if _mundo_n != null:
				_mundo_n.gota()
			sonido.reproducir("cera_cae")
			_pista(PISTA_BOLA)
			_guia("bola"))
	_noche.derramado.connect(func(perdido: float) -> void:
		if _es_noche() and perdido > 0.0 and _mundo_n != null:
			_mundo_n.derrame()
		if _es_noche() and _derrame_visible and roundi(perdido) > 0:
			_poner_perdida(_texto_perdida(), PantallaPrueba.ALERTA)
		# Con `[sonido] cripta`, el derrame en su talla (sin él, `derrame` no hace nada).
		if _es_noche() and perdido > 0.0 and _son != null:
			_son.derrame(perdido))
	_noche.hora_cumplida.connect(_al_cumplir)
	# LO QUE DESPIERTA LA CERA: con `[libro] despertares` apagado no sale nunca.
	if not _reglas.despertar_actua.is_connected(_al_actuar_despertar):
		_reglas.despertar_actua.connect(_al_actuar_despertar)
	# EL ÁBSIDE ENCENDIDO: con `[sala] subir_vale` a 1 no sale nunca.
	if not _reglas.abside_cambiado.is_connected(_al_cambiar_abside):
		_reglas.abside_cambiado.connect(_al_cambiar_abside)
	# LAS MEJORAS: la pala corta la cuenta de braseros seguidos (sin mejoras, no hace nada).
	mesa.flipper_golpeado.connect(func(_q: Vector2, _f: float) -> void: _reglas.toca_pala())
	_noche.amanece.connect(func() -> void:
		if not _es_noche():
			return
		_hora_en_toque = true
		if _mundo_n != null:
			_mundo_n.alba()
		sonido.reproducir("alba"))
	_noche.vela_apagada.connect(func() -> void:
		if not _es_noche():
			return
		if _mundo_n != null:
			_mundo_n.apagar()
		if _son != null:
			_son.callar_campanadas()
			_son.callar_chorro()
		# Con la vela apagada ya no hay nada que aprender: la pista se va.
		_quitar_pistas()
		sonido.reproducir("vela_apagada"))
	# Con `[sonido] cripta` y `mesa_cripta`: cada pieza pide su golpe desde aquí, que
	# sabe qué pieza es (la mesa pide «bumper», «target»… sin decirlo, y el sonido de la
	# noche los calla). Los postes no pasan por `_golpe`: van por su señal.
	mesa.bumper_golpeado.connect(func(q: Vector2, _f: float) -> void: _sonar_bumper(q))
	mesa.slingshot_golpeado.connect(func(q: Vector2, _f: float) -> void:
		_golpe_mesa("goma", "goma@izq" if q.x < MITAD_MESA_X else "goma@der"))
	mesa.poste_golpeado.connect(func(q: Vector2, _f: float) -> void:
		_golpe_mesa("poste", "poste@%d" % _cercano(mesa.postes, q)))
	# Las dianas comparten la clave de los 70 ms con su banco entero (no cada una la suya);
	# con `[sonido] dianas_sueltas` (17-dic), cada una la suya (`_clave_diana`).
	mesa.target_abatido.connect(func(q: Vector2, banco: int) -> void:
		_golpe_mesa(PIEZA_DE_BANCO.get(_clave_banco(banco), "lapida"), _clave_diana(q, banco)))
	mesa.girador_girado.connect(func(_q: Vector2, i: int, _f: float) -> void:
		_golpe_mesa("torno", "torno@%d" % i))
	mesa.platillo_capturado.connect(func(_q: Vector2, i: int) -> void:
		_golpe_mesa("relicario" if i == MesaGrande.PLATILLO_RELICARIO else "sarcofago",
			"platillo@%d" % i))
	mesa.rampa_entrada.connect(func(_q: Vector2, i: int) -> void: _sonar_entrada(i))

func _al_cambiar_campana(carga: float, _llena: bool, armada: bool) -> void:
	if _es_noche():
		if carga > _carga_antes + 1.0e-6:
			# Con `[sonido] cripta`, el golpe de carga, igual cada vez; sin él, el tintín
			# de carga del 7-dic, que sube de tono con la carga.
			if _son != null and _son.cripta:
				sonido.reproducir("carga")
			else:
				sonido.reproducir("esquila_carga", 1.0 + carga * 0.5)
			_pista(PISTA_CARGA)
			_guia("carga")
		if armada and not _armada_antes:
			# El sonido de armarse lo pide la escena de siempre («atrasar», que el
			# sonido de la noche convierte en la esquila).
			_pista(PISTA_ARMADA)
			_guia("lista")
	_carga_antes = carga
	_armada_antes = armada

func _al_cumplir(n: int) -> void:
	if not _es_noche():
		return
	_hora_en_toque = true
	if _mundo_n != null:
		_mundo_n.hora(n)
	# La del alba suena como alba (la pide `amanece`), no con campanadas. Y corta
	# lo que quedara por sonar de la hora de antes: el alba no se oye debajo.
	if _son != null:
		if n == _noche.horas_alba:
			_son.callar_hora()
		else:
			_son.dar_hora(n)
	if n == _noche.horas_alba - 1:
		_pista(AVISO_ALBA, true)
	_al_cumplir_hora(n)

## LA MESA DE CRIPTA (`[sonido] mesa_cripta`, paso 4): el golpe de una pieza. `pieza` es
## la clave de sus 70 ms (cada brasero, cada poste… la suya). Sin `cripta` y
## `mesa_cripta`, el sonido de la noche no hace nada con esto.
func _golpe_mesa(nombre: String, pieza: String) -> void:
	if _son != null:
		_son.golpe_mesa(nombre, pieza)

## La clave de los 70 ms de una diana abatida en `q` (el centro de la diana, que es lo que
## manda la mesa) del banco `banco`: la del banco entero («banco@N», de serie) o, con
## `[sonido] dianas_sueltas`, la de esa diana sola («diana@K», K su número en `mesa.targets`).
func _clave_diana(q: Vector2, banco: int) -> String:
	if _son == null or not _son.dianas_sueltas:
		return "banco@%d" % banco
	var mejor := -1
	var d_mejor := INF
	for k in mesa.targets.size():
		var d := mesa.targets[k].centro().distance_squared_to(q)
		if d < d_mejor:
			d_mejor = d
			mejor = k
	return "diana@%d" % mejor

## Un bumper: BRASERO abajo e INCENSARIO arriba (la misma raya que las reglas,
## `ReglasNoche.clave_de`), cada uno con su número (0, 1, 2) para los afinados.
func _sonar_bumper(q: Vector2) -> void:
	if _son == null:
		return
	var i := _cercano(mesa.bumpers, q)
	var n := i % 3 if i >= 0 else 0
	if q.y < MesaGrande.ZONA_ABSIDE.end.y:
		_golpe_mesa(_son.nombre_incensario(n), "bumper@%d" % i)
	else:
		_golpe_mesa(_son.nombre_brasero(n), "bumper@%d" % i)
		# Con la mejora de los braseros, el k-ésimo seguido suena además a lo suyo. La cuenta
		# ya lleva este golpe: las reglas (`_golpe`) oyen a la mesa antes que esto.
		var m = _reglas.mejoras
		if m != null and _es_noche() and not _noche.terminada and m.tiene("braseros"):
			_son.brasero_seguido(m.racha_braseros)

## Entrar en un raíl: el saque (la lanzadera, en el CAMPANARIO), un SUMIDERO o cualquiera
## de los otros siete, que suenan igual.
func _sonar_entrada(indice: int) -> void:
	if indice < 0 or indice >= mesa.rampas.size():
		return
	var nombre := mesa.rampas[indice].nombre
	if nombre == "lanzadera":
		_golpe_mesa("saque", nombre)
	elif nombre.begins_with("sumidero"):
		_golpe_mesa("sumidero", nombre)
	else:
		_golpe_mesa("rail_entrar", nombre)

## El índice del punto de `puntos` más cercano a `q` (−1 si no hay ninguno).
func _cercano(puntos: Array[Vector2], q: Vector2) -> int:
	var mejor := -1
	var d_mejor := INF
	for k in puntos.size():
		var d := puntos[k].distance_squared_to(q)
		if d < d_mejor:
			d_mejor = d
			mejor = k
	return mejor

## LAS MEJORAS, en la grabación: un renglón `n_oferta` al abrirse cada oferta (su
## número, los sitios encendidos y lo que ofrecen) y otro `n_mejora` al coger cada
## una (la mejora, el sitio y el número de la oferta). Solo con `[mejoras]
## encendidas = true` (con false `mejoras` es null y no se conecta nada); una vez,
## aunque `aplicar` se llame en cada noche (reutiliza la misma `mejoras`). Desde el 22-dic,
## con cada una va además su sonido y lo que se lee junto a la vela.
func _conectar_mejoras() -> void:
	var m = _reglas.mejoras
	if m == null:
		return
	if not m.oferta_abierta.is_connected(_al_abrir_oferta):
		m.oferta_abierta.connect(_al_abrir_oferta)
	if not m.mejora_cogida.is_connected(_al_coger_mejora):
		m.mejora_cogida.connect(_al_coger_mejora)
	if not m.vela_de_fila_dada.is_connected(_al_dar_vela):
		m.vela_de_fila_dada.connect(_al_dar_vela)
	if not m.mejora_actua.is_connected(_al_actuar_mejora):
		m.mejora_actua.connect(_al_actuar_mejora)

## Una mejora acaba de actuar: lo que suena lo sabe el sonido (`[sonido] mejoras`). Y, con
## `[mejoras] se_nota`, se lee que el CUENCO ha salvado el repique, y que el PABILO guarda la vela
## (aquí solo se le pone el papel: el texto sale mientras la guarda, en `_correr_guarda`).
func _al_actuar_mejora(mejora: String, cuanto: float) -> void:
	if not _es_noche() or _reglas.mejoras == null:
		return
	if _son != null:
		_son.mejora_actua(mejora, cuanto, _reglas.mejoras.cuenco_lleno)
	if not _se_nota:
		return
	if mejora == "pabilo":
		_crear_junto_vela()
	elif mejora == "cuenco" and not _reglas.mejoras.cuenco_lleno and roundi(cuanto) > 0:
		_poner_perdida(CUENCO_GUARDA, MejorasNoche.color_de("cuenco").linear_to_srgb())

func _al_abrir_oferta(numero: int) -> void:
	var m = _reglas.mejoras
	if m == null:
		return
	_apunta("n_oferta", numero, "+".join(PackedStringArray(m.encendidos.keys())),
		"+".join(PackedStringArray(m.encendidos.values())))
	if _es_noche() and _son != null:
		_son.oferta_abierta()
	_guia("oferta")

func _al_coger_mejora(mejora: String, sitio: String) -> void:
	var m = _reglas.mejoras
	_apunta("n_mejora", mejora, sitio, m.ofertas_hechas if m != null else 0)
	if not _es_noche():
		return
	if _son != null:
		_son.mejora_cogida(mejora)
	if m != null and _letrero_mejoras >= 1:
		_poner_letrero(mejora)

## Una fila ha dado vela con su mejora: los segundos que han entrado y los que valía. Suena
## (`[sonido] mejoras`) y, con `[mejoras] se_nota`, se lee junto a la vela: «+12 s», los que
## han entrado de verdad, o «NO CABE MÁS VELA» si no cabían. Que quepa o no lo dice
## `MejorasNoche.no_cabe`, el mismo corte para lo que se lee, lo que suena y la gota que se ve.
## Una fila que vale menos de medio segundo y entra entera se lee con su decimal («+0,4 s»).
func _al_dar_vela(entraron: float, valia: float) -> void:
	if not _es_noche():
		return
	var nc := MejorasNoche.no_cabe(entraron, valia)
	if _son != null:
		_son.gota_de_cera(0.0 if nc else entraron)
	if not _se_nota:
		return
	_avisar_junto_vela(NO_CABE if nc else _mas_segundos(entraron), MejorasNoche.color_de("vela").linear_to_srgb())

## «+12 s»; menos de medio segundo, con su decimal: «+0,4 s».
static func _mas_segundos(entraron: float) -> String:
	var s := int(round(entraron))
	return ("+%d s" % s) if s > 0 else ("+%.1f s" % entraron).replace(".", ",")

## Un aviso junto a la vela. Se guardan los tres últimos; con lo que despierta la cera, cuatro: la
## primera campanada con dos horas da dos de la cera ganada y los dos suyos.
func _avisar_junto_vela(texto: String, color: Color) -> void:
	_crear_junto_vela()
	_avisos_vela.append({"texto": texto, "color": color, "t": 0.0})
	while _avisos_vela.size() > (4 if _cera_despierta() else 3):
		_avisos_vela.remove_at(0)

## ¿Puede haber avisos de lo que despierta la cera? Sin libro no hay cera: todo, como sin la línea.
func _cera_despierta() -> bool:
	return _reglas.con_despertares and _reglas.libro != null

## LO QUE DESPIERTA LA CERA acaba de actuar en esta campanada: la primera, que vale doble, o los
## segundos de más por hora. De esos se dice lo que ha entrado de verdad, que son siempre todos: la
## vela crece lo que valen justo antes (`ReglasNoche._crecer`). Si un día no entraran, no se dice nada.
func _al_actuar_despertar(cual: String, entraron: float, valia: float) -> void:
	if not _es_noche():
		return
	if cual == "doble":
		_avisar_junto_vela(CAMPANADA_DOBLE, PantallaPrueba.ORO)
	elif cual == "regalo" and not MejorasNoche.no_cabe(entraron, valia):
		_avisar_junto_vela((POR_LA_CERA if _persona == "INVITADO" else POR_TU_CERA) % _mas_segundos(entraron), PantallaPrueba.ORO)

## EL ÁBSIDE se ha encendido (se ha completado la ESCALINATA) o se ha apagado. Al encenderse suena
## el prenderse de la vela, más agudo; al apagarse, nada.
func _al_cambiar_abside(encendido: bool) -> void:
	if not encendido or not _es_noche():
		return
	_guia_subio = true
	_crear_junto_vela()
	sonido.reproducir("vela_enciende", 1.5)

## Lo que se enseña del ÁBSIDE: 0 nada, 1 se puede subir (aro en la boca), 2 encendido. Solo dibuja:
## ninguna regla lo lee (la bola se mira cada fotograma, y la grabación no la lleva tan seguida).
## Con una oferta abierta o la campana lista no hay aro: las frases de esas dos hablan de OTRAS luces.
func _que_aro() -> int:
	if _reglas.subir_vale <= 1.0 or not _es_noche() or _noche.terminada:
		return 0
	if _reglas.abside_encendido:
		return 2
	var m = _reglas.mejoras
	if _noche.en_saque or _bola_arriba() or _noche.armada or (m != null and not m.encendidos.is_empty()):
		return 0
	return 1

# --------------------------------------------------------------------- el libro

## EL LIBRO, en la grabación y en la pantalla: un renglón `n_mision` al cumplirse la misión
## (cuál, si era la normal o la fácil, y su premio) y un `n_cera` cada vez que entra cera
## (cuánta, de qué y la que va de la noche). Solo con `[libro] encendido = true`; con false
## `libro` es null y no se conecta nada.
func _conectar_libro() -> void:
	var l = _reglas.libro
	if l == null:
		return
	if not l.mision_cumplida.is_connected(_al_cumplir_mision):
		l.mision_cumplida.connect(_al_cumplir_mision)
	if not l.cera_ganada.is_connected(_al_ganar_cera):
		l.cera_ganada.connect(_al_ganar_cera)

func _al_cumplir_mision(id: String, version: String, premio: String) -> void:
	# (Detrás de la portada la mesa juega sola: ahí no cuenta nada.)
	if not _es_noche():
		return
	_apunta("n_mision", id, version, premio)
	if _son != null:
		_son.mision_cumplida()
	_crear_junto_vela()
	var que := premio.get_slice(":", 1)
	_logro = {"nombre": MISION_CUMPLIDA, "color": PantallaPrueba.ORO, "t": 0.0,
		"renglones": PackedStringArray([("MAÑANA: %s" % MejorasNoche.nombre_de(que))
			if premio.begins_with("mejora:") else "+%s DE CERA" % que])}

## Entra cera: una vela más en la sala por cada una. La de las horas se dice con sus gotas y
## su «+2 DE CERA»; la de una misión ya la dice el aviso de la misión.
func _al_ganar_cera(n: int, de: String) -> void:
	if not _es_noche():
		return
	_apunta("n_cera", n, de, _reglas.libro.cera_noche)
	_poner_cera(int(_libro_lleva.get("cera", 0)) + int(_reglas.libro.cera_noche))
	if de != "hora":
		return
	_guia("cera")
	if _son != null:
		_son.cera_ganada(n)
	_avisar_junto_vela("+%d DE CERA" % n, PantallaPrueba.ORO)

## Las velas de la sala, con la cera de toda la vida de quien juega. `de_golpe`, las de otras
## noches: salen ya encendidas; las que se ganan jugando prenden una a una.
func _poner_cera(total: int, de_golpe: bool = false) -> void:
	if _mundo_n != null:
		_cera_puesta = true
		_mundo_n.poner_cera(total, de_golpe)

## Lo que `persona` trae de otras noches, y el libro y el reparto de las mejoras empezados con
## ello. Sin libro no lee nada ni enciende velas (y apaga las que hubiera, si se ha apagado el
## libro con el juego abierto).
func _abrir_libro(persona: String) -> void:
	_libro_lleva = {}
	if _reglas.libro == null:
		_reglas.empezar_con({})
		if _cera_puesta:
			_poner_cera(0)
			_cera_puesta = false
		return
	_libro_lleva = Progreso.de(Progreso.leer(_dir_registro), persona)
	_reglas.empezar_con(_libro_lleva)
	_poner_cera(int(_libro_lleva["cera"]), true)

## Una frase de las que van en mayúsculas junto a la vela, para un cartel.
static func _en_frase(texto: String) -> String:
	return texto.left(1) + texto.substr(1).to_lower()

## El premio, detrás de su misión: «mejora TRES GOLPES» o «3 de cera».
static func _premio_en_frase(premio: String) -> String:
	var que := premio.get_slice(":", 1)
	return ("mejora %s" % MejorasNoche.nombre_de(que)) if premio.begins_with("mejora:") else "%s de cera" % que

## La misión que se enseña junto a la vela: de las que aún se pueden cumplir esta noche, la que
## más cerca está con lo que se lleva (a igual parte, la primera). {} si ninguna.
func _mision_que_toca() -> Dictionary:
	var l = _reglas.libro
	if l == null or l.cobrada != "":
		return {}
	var elegida := {}
	var mas := -1.0
	for v: Dictionary in l.a_la_vista():
		var parte := float(v["avance"]) / maxf(float(v["pide"]), 1.0)
		if not v["se_paso"] and parte > mas:
			mas = parte
			elegida = v
	return elegida

## LAS MISIONES EN LA PAUSA: un renglón por misión con lo que se lleva y su premio, y la cera de
## esta noche. `llevas`: con lo que dice `_avance_dicho`; si no, como siempre.
func _pausa_libro(llevas: bool = true) -> PackedStringArray:
	var l = _reglas.libro
	if l == null:
		return PackedStringArray()
	var cera := "Cera de esta noche: %d." % l.cera_noche
	if l.cobrada != "":
		return PackedStringArray([_frase_cumplida() + " " + cera])
	var renglones := PackedStringArray()
	for v: Dictionary in l.a_la_vista():
		var avance := _avance_dicho(v) if llevas else str(v["texto_avance"])
		renglones.append("%s · %s · %s" % [_en_frase(v["texto"]), avance.to_lower(),
			_premio_en_frase(v["premio"])])
	if renglones.is_empty():
		return PackedStringArray([l.por_que_ninguna() + " " + cera])
	renglones.insert(0, ("Tu misión. " if renglones.size() == 1 else "Tus misiones. ") + cera)
	return PackedStringArray(["\n".join(renglones)])

## La misión cobrada esta noche y lo que da.
func _frase_cumplida() -> String:
	var l = _reglas.libro
	for v: Dictionary in l.a_la_vista():
		if v["cobrada"]:
			var premio := str(v["premio"])
			return "Misión cumplida: %s. %s" % [str(v["texto"]).to_lower(),
				(TE_ESPERA + "%s." if premio.begins_with("mejora:") else "Te da %s.")
				% _premio_en_frase(premio)]
	return ""

## Lo que faltó de una misión: «te faltó 1 campanada».
func _lo_que_falto(v: Dictionary, clase: String) -> String:
	if v["se_paso"]:
		return "no llegaste a tiempo"
	var n := int(v["pide"]) - int(v["mejor"])
	var que: Array = DE_QUE.get(clase, ["", ""])
	return ("te faltó 1 %s" % que[0]) if n == 1 else "te faltaron %d %s" % [n, que[1]]

## EL LIBRO EN EL CARTEL DEL FINAL y en el corto de dejar la noche (`acabada`: la vela se
## apagó): la misión cumplida y lo que da, o lo que faltó de cada una; lo que espera la próxima
## noche, contado como lo contará ella (con esta ya sumada); y la cera.
## Si `misiones.cfg` está mal, aquí no se dice nada de la próxima noche: su error lo pone detrás
## quien pinta el cartel (`_con_error`).
func _parrafos_libro(acabada: bool) -> PackedStringArray:
	var p := PackedStringArray()
	_fin_proxima = ""
	_fin_despierta = ""
	_fin_despierta_corta = ""
	_fin_falta = ""
	var l = _reglas.libro
	if l == null:
		return p
	# Las de la próxima noche salen del fichero de AHORA, que ha podido cambiar jugando.
	var otro := _leer_misiones()
	if not l.cobra(acabada):
		var pierdes := PackedStringArray()
		if l.cera_noche > 0:
			pierdes.append("%d de cera" % l.cera_noche)
		if l.cobrada != "":
			pierdes.append("la misión que habías cumplido")
		p.append("Al dejarla a medias pierdes %s." % _lista(pierdes) if not pierdes.is_empty()
			else "Dejada a medias, no da cera ni misiones.")
		return p
	# Las de esta noche.
	var hoy: Array[Dictionary] = l.a_la_vista()
	if l.cobrada != "":
		p.append(_frase_cumplida())
	elif not hoy.is_empty():
		var renglones := PackedStringArray(["Tu misión:" if hoy.size() == 1 else "Tus misiones:"])
		for i in hoy.size():
			renglones.append("%s · %s" % [_en_frase(hoy[i]["texto"]), _lo_que_falto(hoy[i], _clase_de(l, hoy[i]["id"]))])
		p.append("\n".join(renglones))
	# Las de la próxima.
	var estado := _libro_lleva.duplicate(true)
	Progreso.sumar_noche(estado, l.noche(acabada, _reglas.mejoras.ofertas_hechas if _reglas.mejoras != null else 0))
	if otro != null and _error_misiones == "":
		otro.aplicar(_num)
		otro.empezar(estado)
		_fin_proxima = _la_proxima(otro, hoy, l.cobrada)
		p.append(_fin_proxima)
	var total := int(estado["cera"])
	p.append("Cera de esta noche: %d. En total: %d.%s" % [l.cera_noche, total,
		CERA_QUE_ES if total < CERA_SE_EXPLICA else ""])
	# Lo que despierta. Con las misiones mal, la próxima noche no hay libro: no se promete nada.
	if _reglas.con_despertares and otro != null and _error_misiones == "":
		var con := total + _reglas.cera_prestada
		var nuevos := _despiertan_con(con)
		if not nuevos.is_empty():
			_fin_despierta = "LA CERA HA DESPERTADO: %s." % _que_despierta(nuevos)
			_fin_despierta_corta = "LA CERA HA DESPERTADO %s." % ("1 COSA" if nuevos.size() == 1 else "%d COSAS" % nuevos.size())
			p.append(_fin_despierta)
		elif _reglas.siguiente_con(con) != "":
			_fin_falta = _falta_de_cera(con) + "."
			p.append(_fin_falta)
	return p

## Lo que se despierta con esa cera y esta noche no lo estaba.
func _despiertan_con(cera: int) -> Array[String]:
	var nuevos: Array[String] = []
	for d in _reglas.despiertos_con(cera):
		if not _reglas.despiertos.has(d):
			nuevos.append(d)
	return nuevos

## Lo que hace cada uno de esa lista, seguido: «LA CAMPANA EMPIEZA MEDIO LLENA; EMPIEZAS CON…».
func _que_despierta(cuales: Array[String]) -> String:
	var que := PackedStringArray()
	for d in cuales:
		que.append(ReglasNoche.DESPIERTA_QUE[d])
	return "; ".join(que)

## «TE FALTAN 4 DE CERA PARA: 1 ÁNIMA YA ENCENDIDA», sin punto. "" con todo despierto.
func _falta_de_cera(cera: int) -> String:
	var cual: String = _reglas.siguiente_con(cera)
	if cual == "":
		return ""
	var n := int(_reglas.umbral[cual]) - cera
	return ("TE FALTA 1 DE CERA PARA: %s" % ReglasNoche.DESPIERTA_PARA[cual]) if n == 1 \
		else "TE FALTAN %d DE CERA PARA: %s" % [n, ReglasNoche.DESPIERTA_PARA[cual]]

func _clase_de(l: LibroNoche, id: String) -> String:
	for m: Dictionary in l.misiones:
		if m["id"] == id:
			return m["clase"]
	return ""

## Qué misiones habrá la próxima noche, dicho contra las de `hoy` SIN la `cobrada` (que no
## vuelve): las nuevas y las que serán más fáciles, por su texto; si no hay de esas, las que
## siguen; y «las mismas» solo si lo son. Deja en `_fin_proxima_corta` lo mismo sin nombrarlas.
func _la_proxima(l: LibroNoche, hoy: Array[Dictionary], cobrada: String) -> String:
	var nuevas := PackedStringArray()
	var menos := PackedStringArray()
	var todas := PackedStringArray()
	var de_hoy := {}
	for v in hoy:
		if v["id"] != cobrada:
			de_hoy[v["id"]] = v["texto"]
	var manana := l.a_la_vista()
	if manana.is_empty():
		_fin_proxima_corta = l.por_que_ninguna()
		return _fin_proxima_corta
	for v in manana:
		var texto := str(v["texto"]).to_lower()
		todas.append(texto)
		if not de_hoy.has(v["id"]):
			nuevas.append(texto)
		elif de_hoy[v["id"]] != v["texto"]:
			menos.append(texto)
	var t := PackedStringArray()
	var corta := PackedStringArray()
	if not nuevas.is_empty():
		corta.append("Hay una misión nueva para la próxima noche." if nuevas.size() == 1
			else "Hay misiones nuevas para la próxima noche.")
		t.append(("Misión nueva para la próxima noche: %s." if nuevas.size() == 1
			else "Misiones nuevas para la próxima noche: %s.") % "; ".join(nuevas))
	if menos.size() == 1:
		t.append("La próxima noche una es más fácil: %s." % menos[0])
		corta.append("La próxima noche una es más fácil.")
	elif not menos.is_empty():
		# Sin repetirlas (están en la portada): con un error en los números, no cabrían.
		t.append("La próxima noche %s son más fáciles." % (("las %d" if menos.size() == manana.size() else "%d") % menos.size()))
		corta.append(t[t.size() - 1])
	if not t.is_empty():
		_fin_proxima_corta = " ".join(corta)
		return " ".join(t)
	var una := manana.size() == 1
	if manana.size() < de_hoy.size():
		# Alguna de hoy ya no puede salir (su premio ya lo tiene): se dice cuáles quedan.
		_fin_proxima_corta = "Para la próxima noche sigue una de ellas." if una \
			else "Para la próxima noche siguen %d de ellas." % manana.size()
		# El verbo, en su renglón: `probar_sonido.gd` lee de este fichero todo « else "palabra",» como
		# el nombre de un golpe de la mesa, y «siguen» no lo es.
		var verbo := "sigue" if una else "siguen"
		return "Para la próxima noche %s: %s." % [verbo, "; ".join(todas)]
	if cobrada != "":
		_fin_proxima_corta = "La otra sigue para la próxima noche." if una \
			else "Las otras %s siguen para la próxima noche." % ("dos" if manana.size() == 2 else str(manana.size()))
	else:
		_fin_proxima_corta = "La próxima noche te espera la misma misión." if una else "La próxima noche te esperan las mismas."
	return _fin_proxima_corta

## EL LIBRO EN LA PORTADA: las misiones de la noche que empezaría quien jugó la última vez (la
## de «JUGAR COMO…»), con su premio; y, con `[libro] despertares`, la cera que le falta para lo
## siguiente (`_portada_falta`, el último renglón: `_mostrar_portada` lo quita si no cabe).
func _portada_libro(persona: String) -> PackedStringArray:
	if _error_misiones != "":
		return PackedStringArray([ERROR_MISIONES % _error_misiones])
	var l = _reglas.libro
	if l == null:
		return PackedStringArray()
	var renglones := PackedStringArray()
	for v: Dictionary in l.a_la_vista():
		renglones.append("%s · %s" % [_en_frase(v["texto"]), _premio_en_frase(v["premio"])])
	if renglones.is_empty():
		renglones.append("%s: %s" % [persona, l.por_que_ninguna()])
	else:
		renglones.insert(0, "%s · %d DE CERA · %s" % [persona, int(_libro_lleva.get("cera", 0)),
			"MISIÓN" if renglones.size() == 1 else "MISIONES"])
	if _reglas.con_despertares:
		_portada_falta = _falta_de_cera(int(_libro_lleva.get("cera", 0)) + _reglas.cera_prestada)
		if _portada_falta != "":
			renglones.append(_portada_falta)
	return PackedStringArray(["\n".join(renglones)])

# ------------------------------------------------------- lo que se lee junto a la vela

## EL LETRERO DE LA MEJORA QUE SE ACABA DE COGER: su nombre, en su color, y debajo lo que
## hace. Si se coge otra antes de que se vaya, sale la nueva en su lugar.
func _poner_letrero(mejora: String) -> void:
	var m = _reglas.mejoras
	if m == null or _vista == null:
		return
	_crear_junto_vela()
	_letrero = {"nombre": MejorasNoche.nombre_de(mejora),
		"renglones": _renglones_del_letrero(m.frase_de(mejora)),
		"color": MejorasNoche.color_de(mejora).linear_to_srgb(), "t": 0.0}

## La frase del letrero en renglones que caben. Con `[ayuda] mas_claro`, parejos: llenando el primero,
## la de la VELA dejaba una «S» sola en el segundo.
func _renglones_del_letrero(frase: String) -> PackedStringArray:
	var ancho := LETRERO_ANCHO
	var renglones := _vista._renglones(_vista._letra_nombre, PantallaPrueba.DESC, frase, ancho)
	while _mas_claro and ancho > 60.0:
		ancho -= 4.0
		var mas_estrecho := _vista._renglones(_vista._letra_nombre, PantallaPrueba.DESC, frase, ancho)
		if mas_estrecho.size() > renglones.size():
			break
		renglones = mas_estrecho
	return renglones

## AL EMPEZAR LA NOCHE, lo que la cera tiene despierto: en el mismo letrero, solo lo que más cera
## pide (los demás, en la pausa, si `pausa_explica` y si caben). Si se coge una mejora antes de que se
## vaya, sale la mejora.
func _poner_letrero_despierto() -> void:
	var cual: String = _reglas.ultimo_de(_reglas.despiertos)
	if cual == "" or _vista == null:
		return
	_crear_junto_vela()
	_letrero = {"nombre": LETRERO_CERA_INVITADO if _persona == "INVITADO" else LETRERO_CERA, "color": PantallaPrueba.ORO, "t": 0.0,
		"renglones": _vista._renglones(_vista._letra_nombre, PantallaPrueba.DESC, ReglasNoche.DESPIERTA_QUE[cual], LETRERO_ANCHO)}

## El papel en que se pinta lo de junto a la vela, la primera vez que hace falta. Va dentro
## de la pantalla de la prueba y DEBAJO de su tinta: el cartel (la pausa, el final) lo tapa.
func _crear_junto_vela() -> void:
	if _junto_vela != null or _vista == null:
		return
	_junto_vela = Control.new()
	_junto_vela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_junto_vela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_junto_vela.draw.connect(_dibujar_junto_vela)
	_vista.add_child(_junto_vela)
	_vista.move_child(_junto_vela, 1)

## Fuera el letrero y los avisos (al acabar la noche, al empezar otra y en la portada).
func _quitar_junto_vela() -> void:
	_letrero = {}
	_logro = {}
	_perdida = {}
	_avisos_vela.clear()
	_guarda_a = 0.0
	_guarda_hueco = 0.0
	_alza = 0.0
	if _junto_vela != null:
		_junto_vela.queue_redraw()

## Su reloj: solo corre jugando (en la pausa se queda como estaba, debajo del cartel).
func _correr_junto_vela(delta: float) -> void:
	if _junto_vela == null:
		return
	if _estado == Estado.JUGANDO:
		# La misión cumplida va delante: mientras se lee, el letrero de la mejora espera.
		if not _logro.is_empty():
			_logro["t"] = float(_logro["t"]) + delta
			if float(_logro["t"]) >= LOGRO_DURA:
				_logro = {}
		elif not _letrero.is_empty():
			_letrero["t"] = float(_letrero["t"]) + delta
			if float(_letrero["t"]) >= LETRERO_DURA:
				_letrero = {}
		var vivos: Array[Dictionary] = []
		for a in _avisos_vela:
			a["t"] = float(a["t"]) + delta
			if float(a["t"]) < AVISO_VELA_DURA:
				vivos.append(a)
		_avisos_vela = vivos
		if not _perdida.is_empty():
			_perdida["t"] = float(_perdida["t"]) + delta
			if float(_perdida["t"]) >= PERDIDA_DURA:
				_perdida = {}
		_correr_guarda(delta)
	_junto_vela.queue_redraw()

## «NO SE GASTA VELA» (`[mejoras] se_nota`): sale mientras el PABILO guarda la vela y, cuando
## vuelve a arder, se va. Tiene un sitio y no se mueve de él: el de los avisos, y los que nacen
## con él puesto van por encima; si al salir ya había alguno, se pone él por encima de todos. Solo
## le hace apartarse un letrero más alto que salga debajo (una mejora recién cogida).
func _correr_guarda(delta: float) -> void:
	var m = _reglas.mejoras
	var otros := _alto_avisos()
	var sitio := _sitio_de_avisos()
	if _guarda_a <= 0.0 and _alza <= 0.0:
		_guarda_base = sitio
	elif sitio.y < _guarda_base.y - 8.0 or absf(sitio.x - _guarda_base.x) > 8.0:
		_guarda_base = sitio
		_guarda_a = 0.0
	# Con lo que despierta la cera pueden ser cuatro avisos, y con los destellos debajo no queda sitio
	# por encima: ahí espera a que se vayan, que salirse de la pantalla es no salir.
	var tope := sitio.y - _vista._letra_cifra.get_ascent(NO_ARDE_CUERPO) - AVISO_BORDE if _cera_despierta() else INF
	var no_cabe := _guarda_a <= 0.0 and _alza <= 0.0 and otros > tope
	if _se_nota and m != null and m.pabilo_guarda and _noche.encendida and not _noche.terminada and not no_cabe:
		if _guarda_a <= 0.0:
			_guarda_hueco = otros if _alza <= 0.0 else 0.0
		_guarda_cola = GUARDA_COLA
		_guarda_a = minf(_guarda_a + delta / GUARDA_SALE, 1.0)
	elif _guarda_a > 0.0:
		_guarda_cola -= delta
		if _guarda_cola <= 0.0:
			_guarda_a = maxf(_guarda_a - delta / GUARDA_FUNDE, 0.0)
	if _guarda_a <= 0.0:
		_guarda_hueco = 0.0
	elif _guarda_hueco > 0.0:
		_guarda_hueco = maxf(_guarda_hueco, minf(otros, tope))
	if _guarda_a > 0.0 and _guarda_hueco <= 0.0:
		_alza = AVISOS_ALZA
	elif otros <= 0.0:
		_alza = 0.0

## Los destellos de la vela («+N s», «−N s») que hay ahora.
func _cuantos_destellos() -> int:
	var n := 0
	for dd: Dictionary in _vista._destellos:
		var texto := str(dd["texto"])
		if texto.begins_with("+") or texto.begins_with("−") or texto.begins_with("-"):
			n += 1
	return n

## Lo que hay que subir desde el sitio de los avisos para quedar por encima de todos (0: no hay).
func _alto_avisos() -> float:
	var n := _cuantos_destellos()
	if n == 0 and _avisos_vela.is_empty():
		return 0.0
	if _cera_despierta() and not _avisos_vela.is_empty():
		# Lo que mide la pila de verdad, ya subida (`_rect_aviso`), y el pie de «NO SE GASTA VELA».
		var f := _vista._letra_cifra
		return AVISO_SUBE + _pila_avisos(0) + f.get_ascent(_cuerpo_aviso(str(_avisos_vela[0]["texto"]))) \
			+ (30.0 * float(n) + 20.0 if n > 0 else 0.0) + f.get_descent(NO_ARDE_CUERPO) + 3.0
	return 30.0 + 30.0 * float(_avisos_vela.size()) + (30.0 * float(n) + 20.0 if n > 0 else 0.0)

## Dónde está «NO SE GASTA VELA», en el lienzo. Vacía si no se ve.
func _rect_guarda() -> Rect2:
	if _guarda_a <= 0.0 or _vista == null:
		return Rect2()
	var f := _vista._letra_cifra
	var base := _base_avisos() - Vector2(0.0, _guarda_hueco)
	var ancho := _vista._ancho(f, NO_ARDE_CUERPO, NO_ARDE)
	return Rect2(_x_aviso(base.x, ancho), base.y - f.get_ascent(NO_ARDE_CUERPO), ancho,
		f.get_ascent(NO_ARDE_CUERPO) + f.get_descent(NO_ARDE_CUERPO))

## LO QUE SE LEE AL PERDER LA BOLA, encima del número del repique. Si ya había algo, lo nuevo.
func _poner_perdida(texto: String, color: Color) -> void:
	_crear_junto_vela()
	_perdida = {"texto": texto, "color": color, "t": 0.0}

func _perdida_a_medida() -> Array:
	return _sobre_repique_a_medida(str(_perdida["texto"]))

## Con qué cuerpo va un texto encima del número y en qué renglones, para no salirse de su columna
## (que es lo que deja la mesa). En dos renglones no, con el panel plano de la vela: ahí encima va la hora.
func _sobre_repique_a_medida(texto: String) -> Array:
	var f := _vista._letra_nombre
	var cabe := marcador._ancho_esquina(_vista.size)
	for cuerpo in range(PantallaPrueba.MED, PantallaPrueba.PEQ, -1):
		if _vista._ancho(f, cuerpo, texto) <= cabe:
			return [cuerpo, PackedStringArray([texto])]
		if cuerpo < PantallaPrueba.MED and not _vela_plana():
			# Los más parejos: lo más estrecho que no pida otro renglón.
			var renglones := _vista._renglones(f, PantallaPrueba.MED, texto, cabe)
			while _vista._renglones(f, PantallaPrueba.MED, texto, cabe - 4.0).size() == renglones.size():
				cabe -= 4.0
			return [PantallaPrueba.MED, _vista._renglones(f, PantallaPrueba.MED, texto, cabe)]
	return [PantallaPrueba.PEQ, PackedStringArray([texto])]

## Las cajas de sus renglones, en el lienzo, de arriba abajo. Ninguna si no hay nada.
func _cajas_perdida() -> Array[Rect2]:
	return _cajas_sobre_repique("" if _perdida.is_empty() else str(_perdida["texto"]))

## Las cajas de los renglones de un texto escrito encima del número. Ninguna con el texto vacío.
func _cajas_sobre_repique(texto: String) -> Array[Rect2]:
	var cajas: Array[Rect2] = []
	if texto == "" or _vista == null or marcador == null:
		return cajas
	var medida := _sobre_repique_a_medida(texto)
	var cuerpo: int = medida[0]
	var renglones: PackedStringArray = medida[1]
	var f := _vista._letra_nombre
	# El número: su línea base (como `Marcador._dibujar_puntos`) y lo que sube la cifra.
	var y := _vista.size.y - PantallaPrueba.ABAJO - 18.0 - _vista._letra_cifra.get_ascent(PantallaPrueba.GRA) \
		- 4.0 - f.get_descent(cuerpo) - 15.0 * float(renglones.size() - 1)
	for l in renglones:
		var ancho := _vista._ancho(f, cuerpo, l)
		cajas.append(Rect2(_vista.size.x - PantallaPrueba.MARGEN - ancho, y - f.get_ascent(cuerpo), ancho,
			f.get_ascent(cuerpo) + f.get_descent(cuerpo)))
		y += 15.0
	return cajas

## Lo que vale lo de arriba con el ÁBSIDE encendido (`[sala] subir_vale`).
func _texto_arriba() -> String:
	var vale := _reglas.subir_vale
	if is_equal_approx(vale, 2.0):
		return "ARRIBA VALE DOBLE"
	if is_equal_approx(vale, 3.0):
		return "ARRIBA VALE TRIPLE"
	return "ARRIBA VALE × %s" % MejorasNoche._cifra(vale)

## Eso mismo cuando toca leerlo: con el ÁBSIDE encendido, jugando o en la pausa, y sin nada de la bola
## perdida en ese sitio, que manda. "" si no. Se mira la variable y no la señal: otra noche apaga sin
## avisar, y dejar la noche a medias no lo apaga (por eso el final va aparte).
func _arriba_a_la_vista() -> String:
	if not _reglas.abside_encendido or not _pinta_noche() or _estado == Estado.FIN or not _perdida.is_empty():
		return ""
	return _texto_arriba()

## Lo que toca leer en el letrero, uno solo cada vez: la misión recién cumplida, la mejora
## recién cogida o, si no hay ninguna de las dos, la misión que más cerca está (`[libro]
## linea`; sin `t`, no se va). {} si no hay nada.
func _que_letrero() -> Dictionary:
	if not _logro.is_empty():
		return _logro
	if not _letrero.is_empty():
		return _letrero
	return _letrero_de_mision()

## Lo mismo, para dibujar: la misión se monta una vez por fotograma, la primera que se pide
## después de que `_process` la dé por vieja. Entre eso y el dibujo no cambia.
func _letrero_a_la_vista() -> Dictionary:
	if not _logro.is_empty() or not _letrero.is_empty():
		return _que_letrero()
	if not _mision_al_dia:
		_mision_al_dia = true
		_mision_letrero = _letrero_de_mision()
	return _mision_letrero

func _letrero_de_mision() -> Dictionary:
	if not _libro_linea or _reglas.libro == null or not _pinta_noche() or _estado == Estado.FIN \
			or _noche.terminada:
		return {}
	var v := _mision_que_toca()
	if v.is_empty():
		return {}
	if v["texto"] != _mision_texto:
		_mision_texto = v["texto"]
		_mision_renglones = _vista._renglones(_vista._letra_nombre, PantallaPrueba.DESC, _mision_texto, LETRERO_ANCHO)
	return {"nombre": _titulo_de_mision(v), "color": PantallaPrueba.ORO,
		"renglones": _mision_renglones}

## Lo que se lleva de una misión, como se lee junto a la vela y en la pausa: con `[ayuda] mas_claro`,
## «LLEVAS 1 DE 3». Lo que no es una cuenta («CUMPLIDA», «QUEDAN 5:03»…) no cambia.
func _avance_dicho(v: Dictionary) -> String:
	var avance := str(v["texto_avance"])
	if _mas_claro and avance == "%d DE %d" % [v["avance"], v["pide"]]:
		return "LLEVAS " + avance
	return avance

## El título de la misión de junto a la vela. Si con «LLEVAS» no cabe, sin «MISIÓN · »; y si ni así,
## el de siempre.
func _titulo_de_mision(v: Dictionary) -> String:
	var de_siempre := "MISIÓN · %s" % v["texto_avance"]
	var avance := _avance_dicho(v)
	if avance == str(v["texto_avance"]):
		return de_siempre
	for titulo: String in ["MISIÓN · " + avance, avance]:
		if _vista._ancho(_vista._letra_nombre, PantallaPrueba.MED, titulo) <= LETRERO_ANCHO:
			return titulo
	return de_siempre

## La caja del letrero, en el lienzo: pegada a la izquierda y justo encima de la caja del
## candelero (o del panel plano de la vela, en las vistas en que sale él). Vacía sin letrero.
func _caja_letrero() -> Rect2:
	return Rect2() if _vista == null else _caja_de(_que_letrero())

func _caja_de(que: Dictionary) -> Rect2:
	if que.is_empty():
		return Rect2()
	var renglones: PackedStringArray = que["renglones"]
	var grande := not _logro.is_empty()
	var ancho := _vista._ancho(_vista._letra_nombre, LOGRO_CUERPO if grande else PantallaPrueba.MED, str(que["nombre"]))
	for l in renglones:
		ancho = maxf(ancho, _vista._ancho(_vista._letra_nombre, PantallaPrueba.MED if grande else PantallaPrueba.DESC, l))
	var alto := (31.0 if grande else 23.0) + 15.0 * float(renglones.size())
	var suelo := _vista.size.y - 212.0
	if _mundo_n != null:
		var caja := _mundo_n.candelero_en_pantalla()
		if caja.has_area():
			suelo = caja.position.y * _vista.size.y - LETRERO_AIRE
	return Rect2(PantallaPrueba.MARGEN - 8.0, suelo - alto, ancho + 16.0, alto)

func _dibujar_junto_vela() -> void:
	if _vista == null:
		return
	var que := _letrero_a_la_vista()
	if not que.is_empty():
		var grande := not _logro.is_empty()
		var a := 1.0
		if que.has("t"):
			var t := float(que["t"])
			a = clampf(t / 0.15, 0.0, 1.0) * clampf(((LOGRO_DURA if grande else LETRERO_DURA) - t) / 0.5, 0.0, 1.0)
		var r := _caja_de(que)
		var fondo := StyleBoxFlat.new()
		fondo.bg_color = Color(0.03, 0.022, 0.02, 0.72 * a)
		fondo.set_corner_radius_all(2)
		_junto_vela.draw_style_box(fondo, r)
		var col: Color = que["color"]
		_junto_vela.draw_rect(Rect2(r.position, Vector2(2.0, r.size.y)), Color(col, a))
		var p := r.position + Vector2(8.0, 22.0 if grande else 16.0)
		_escribir_junto(_vista._letra_nombre, LOGRO_CUERPO if grande else PantallaPrueba.MED, p, str(que["nombre"]), Color(col, a))
		for l: String in que["renglones"]:
			p.y += 17.0 if grande else 15.0
			_escribir_junto(_vista._letra_nombre, PantallaPrueba.MED if grande else PantallaPrueba.DESC, p, l, Color(PantallaPrueba.MARFIL, a))
	# Los avisos, donde los destellos de la vela y como ellos (suben un poco y se van), por
	# encima de los que haya.
	var n := _cuantos_destellos()
	for i in range(_avisos_vela.size() - 1, -1, -1):
		var r := _rect_aviso(i, n)
		var t := float(_avisos_vela[i]["t"])
		var a := clampf(t / 0.08, 0.0, 1.0) * clampf((AVISO_VELA_DURA - t) / 0.45, 0.0, 1.0)
		var cuerpo := _cuerpo_aviso(str(_avisos_vela[i]["texto"]))
		_escribir_junto(_vista._letra_cifra, cuerpo,
			r.position + Vector2(0.0, _vista._letra_cifra.get_ascent(cuerpo)),
			str(_avisos_vela[i]["texto"]), Color(_avisos_vela[i]["color"] as Color, a))
	var guarda := _rect_guarda()
	if guarda.has_area():
		_escribir_junto(_vista._letra_cifra, NO_ARDE_CUERPO,
			guarda.position + Vector2(0.0, _vista._letra_cifra.get_ascent(NO_ARDE_CUERPO)),
			NO_ARDE, Color(MejorasNoche.color_de("pabilo").linear_to_srgb(), _guarda_a))
	# Y lejos de la vela, encima del repique, lo de la bola perdida.
	var cajas := _cajas_perdida()
	if not cajas.is_empty():
		var medida := _perdida_a_medida()
		var t := float(_perdida["t"])
		var a := clampf(t / 0.12, 0.0, 1.0) * clampf((PERDIDA_DURA - t) / 0.5, 0.0, 1.0)
		for i in cajas.size():
			_escribir_junto(_vista._letra_nombre, medida[0],
				cajas[i].position + Vector2(0.0, _vista._letra_nombre.get_ascent(medida[0])),
				medida[1][i], Color(_perdida["color"] as Color, a))
	# En el mismo sitio, si no hay nada de eso: lo que vale el ÁBSIDE encendido. Fijo, sin aparecer ni irse.
	var arriba := _arriba_a_la_vista()
	if arriba != "":
		var medida := _sobre_repique_a_medida(arriba)
		cajas = _cajas_sobre_repique(arriba)
		for i in cajas.size():
			_escribir_junto(_vista._letra_nombre, medida[0],
				cajas[i].position + Vector2(0.0, _vista._letra_nombre.get_ascent(medida[0])), medida[1][i], PantallaPrueba.ORO)

## Los segundos, con la letra de los destellos; lo largo («+2 DE CERA»), más pequeño, y lo más
## largo («NO CABE MÁS VELA»), lo que haga falta para no meterse en la mesa ni caer encima del
## fuego de la pared (`AVISO_VELA_DESDE`).
func _cuerpo_aviso(texto: String) -> int:
	if texto.begins_with("+") and texto.ends_with(" s"):
		return PantallaPrueba.GRA
	var cuerpo := PantallaPrueba.TITULO
	while cuerpo > PantallaPrueba.MED \
			and _vista._ancho(_vista._letra_cifra, cuerpo, texto) > AVISO_VELA_HASTA - AVISO_VELA_DESDE:
		cuerpo -= 1
	return cuerpo

## El sitio del primer aviso: el de los destellos o, sin candelero ni letrero, encima del panel.
func _base_avisos() -> Vector2:
	return _guarda_base if _guarda_a > 0.0 or _alza > 0.0 else _sitio_de_avisos()

func _sitio_de_avisos() -> Vector2:
	var base := _sitio_destellos()
	return base if base.x >= 0.0 else Vector2(PantallaPrueba.MARGEN, _vista.size.y - 214.0)

## Lo largo se arrima a la izquierda para no meterse en la mesa.
func _x_aviso(x: float, ancho: float) -> float:
	return maxf(minf(x, AVISO_VELA_HASTA - ancho), PantallaPrueba.MARGEN)

## Lo que hay debajo del aviso `i` con lo que despierta la cera. Pueden ser cuatro: cada uno, justo
## encima del de debajo (de 30 en 30, el de arriba se saldría).
func _pila_avisos(i: int) -> float:
	var pila := 0.0
	for j in range(i + 1, _avisos_vela.size()):
		pila += _vista._letra_cifra.get_ascent(_cuerpo_aviso(str(_avisos_vela[j]["texto"]))) + 5.0
	return pila

## Dónde cae el aviso `i` (el último, abajo), con `debajo` destellos de la vela debajo.
func _rect_aviso(i: int, debajo: int) -> Rect2:
	var texto := str(_avisos_vela[i]["texto"])
	var cuerpo := _cuerpo_aviso(texto)
	var base := _base_avisos()
	var f := _vista._letra_cifra
	var ancho := _vista._ancho(f, cuerpo, texto)
	base.x = _x_aviso(base.x, ancho)
	var u := float(_avisos_vela[i]["t"]) / AVISO_VELA_DURA
	var pila := 30.0 * float(_avisos_vela.size() - 1 - i)
	var sube := AVISO_SUBE * (1.0 - pow(1.0 - u, 2.0))
	if _cera_despierta():
		pila = _pila_avisos(i)
		# Y suben, todos lo mismo, hasta que el de arriba llega al borde.
		sube = minf(sube, base.y - AVISO_BORDE - _alza - _pila_avisos(0) \
			- (30.0 * float(debajo) + 20.0 if debajo > 0 else 0.0) - f.get_ascent(_cuerpo_aviso(str(_avisos_vela[0]["texto"]))))
	# (`_alza`: con «NO SE GASTA VELA» debajo, por encima de él.)
	base.y -= _alza + sube + pila \
		+ (30.0 * float(debajo) + 20.0 if debajo > 0 else 0.0)
	return Rect2(base.x, base.y - f.get_ascent(cuerpo), ancho,
		f.get_ascent(cuerpo) + f.get_descent(cuerpo))

## Escribe en el papel de junto a la vela con la sombra fina de la pantalla de la prueba.
func _escribir_junto(f: FontVariation, cuerpo: int, p: Vector2, texto: String, col: Color) -> void:
	_junto_vela.draw_string_outline(f, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1.0, cuerpo,
		maxi(int(cuerpo * 0.25), 2), Color(0.0, 0.0, 0.0, 0.6 * col.a))
	_junto_vela.draw_string(f, p + Vector2(0.0, 1.0), texto, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
		cuerpo, Color(0.0, 0.0, 0.0, 0.7 * col.a))
	_junto_vela.draw_string(f, p, texto, HORIZONTAL_ALIGNMENT_LEFT, -1.0, cuerpo, col)

func _golpe(tipo: String, dato: Variant, donde: Vector2 = Vector2.INF) -> void:
	_reglas.pieza = ReglasNoche.clave_de(tipo, dato, donde)
	_reglas.banco_golpe = ReglasNoche.banco_de(tipo, dato)
	var sumado := _reglas.repique_sumado
	# ¿Es la fila de LÁPIDAS entera, con su mejora ya puesta? Se mira ANTES de las reglas: la
	# fila que da la mejora todavía no la lleva.
	var huesos := tipo == "banco" and _reglas.banco_golpe == MejorasNoche.BANCO_SITIO \
		and _reglas.mejoras != null and _reglas.mejoras.tiene("lapidas") \
		and _es_noche() and not _noche.terminada
	super._golpe(tipo, dato, donde)
	_reglas.pieza = ""
	_reglas.banco_golpe = -1
	if _reglas.repique_sumado > sumado:
		_guia("repique")
	# Con `[sonido] cripta`, un golpe que suma lleva encima los granos del repique que
	# se lleva (sin él, `repique` no hace nada).
	if _es_noche() and _son != null and _reglas.repique_sumado > sumado:
		_son.repique(_reglas.repique)
	if huesos and _son != null:
		_son.fila_de_huesos()

func _al_tocar(rail: String, soltado: float, segundos: float) -> void:
	# La hora y el alba llegan DENTRO del toque, antes que esto: ese toque no da
	# además su campanada suelta, para que las de la hora se puedan contar.
	var con_hora := _hora_en_toque
	_hora_en_toque = false
	super._al_tocar(rail, soltado, segundos)
	if not _es_noche():
		return
	if not con_hora and _son != null:
		var de_oido := _segundos_de_oido(soltado, segundos)
		_son.campanada(de_oido)
		# Con `[sonido] cripta`, el chorro de cascabeles medio segundo después, en la
		# talla de la campanada. Un toque que cumple la hora no da campanada suelta, ni
		# chorro: suena como el 7-dic.
		_son.chorro(de_oido)
	if _mundo_n != null:
		_mundo_n.toque(segundos)
	_pista(PISTA_TOQUE)
	# Si el toque ha encendido un ánima (o ha cumplido la hora), se dice qué son.
	if con_hora or _animas_que_faltan() < ANIMAS:
		_pista(PISTA_ANIMA)
	_guia_del_toque(con_hora, segundos)

## Los segundos por los que suenan la campanada y el chorro de un toque SIN hora: los que
## entraron en la vela (`segundos`, de serie) o, con `[sonido] campanada_por_valor`
## (17-dic) y la vela en su tope tras el toque, lo que valía el toque entero. Sin hora el
## precio no cambia con el toque, así que lo que valía es `soltado / precio` (la misma
## cuenta que `noche.gd::_tocar`, antes del tope). La vela no se toca: solo el oído.
func _segundos_de_oido(soltado: float, segundos: float) -> float:
	if _son == null or not _son.campanada_por_valor or not _noche.con_vela \
			or _noche.vela < _noche.vela_tope or not (_noche.precio > 0.0):
		return segundos
	return maxf(segundos, soltado / _noche.precio)

## Los avisos de la prueba y de la escena de siempre no salen: aquí hablan la
## sala, el sonido y, en las primeras noches, las pistas.
func _avisar(_texto: String, _col: Color) -> void:
	pass

func _refrescar_caza() -> void:
	pass

func _fondo_jugando_solo() -> void:
	super._fondo_jugando_solo()
	_criaturas(false)

## EL RAÍL EN QUE ESTÁ LA BOLA, para el pie de la campana: se apunta al entrar y,
## al salir (completo o fallado), se sigue nombrando `PIE_RAIL_DURA` s más.
func _al_entrar(indice: int, ratio2: float) -> void:
	super._al_entrar(indice, ratio2)
	if not _es_noche() or indice < 0 or indice >= mesa.rampas.size():
		return
	var nombre := mesa.rampas[indice].nombre
	# Con `[sonido] cripta`: la campana lista y se entra en un raíl que la toca (los de
	# `[tocan]`), la soga que se tensa. Si después ese raíl se falla, la soga resbala.
	_soga_en = ""
	if _son != null and _son.cripta and _noche.armada and bool(_reglas.tocan.get(nombre, false)):
		_soga_en = nombre
		sonido.reproducir("soga_tensa")
	if nombre in NO_SE_APUNTAN:
		return
	_rail_pie = nombre
	_rail_dentro = true
	_rail_t = 0.0

func _al_salir(punto: Vector2, indice: int) -> void:
	super._al_salir(punto, indice)
	_dejar_rail(indice)
	_soga_en = ""

func _al_fallar(indice: int, tipo: String) -> void:
	super._al_fallar(indice, tipo)
	_dejar_rail(indice)
	# Con `[sonido] cripta`: el raíl en que se tensó la soga, fallado (no llega o vuelve
	# por donde entró): la soga que resbala y el golpe de piedra.
	if _soga_en != "" and _es_noche() and indice >= 0 and indice < mesa.rampas.size() \
			and mesa.rampas[indice].nombre == _soga_en:
		sonido.reproducir("rail_fallado")
	_soga_en = ""

func _dejar_rail(indice: int) -> void:
	if indice < 0 or indice >= mesa.rampas.size():
		return
	if mesa.rampas[indice].nombre == _rail_pie:
		_rail_dentro = false
		_rail_t = 0.0

func _olvidar_rail() -> void:
	_rail_pie = ""
	_rail_dentro = false
	_rail_t = 0.0

## LO QUE DICE LA CAMPANA, sacado de la tabla `tocan` para que no mienta. Con la
## bola en un raíl, o recién salida, dice qué hace ESE raíl con ella.
func _pies_de_la_noche() -> Dictionary:
	var pies := {"carga": _que_quepa(["SE CARGA EN LOS RAÍLES", "LA CARGAN LOS RAÍLES"]),
		"llena": _que_quepa(["COMPLETA ESE RAÍL Y SE ARMA", "COMPLETA EL RAÍL Y SE ARMA",
			"COMPLÉTALO Y SE ARMA"]),
		"armada": _quien_la_toca(),
		"toca": _que_quepa(["EL TOQUE ALIMENTA LA VELA", "ALIMENTA LA VELA"])}
	if _rail_pie == "" or not _pinta_noche():
		return pies
	var r := _reglas_grande.rotulo(_rail_pie)
	var la := "LA" if r.ends_with("A") else "LO"
	if float(_reglas.carga_x.get(_rail_pie, 1.0)) > 0.0:
		pies["carga"] = _que_quepa([r + " · CARGA LA CAMPANA", r + " · LA CARGA", r])
	else:
		pies["carga"] = _que_quepa([r + " · NO LA CARGA", r])
	if _noche.llena_por == _rail_pie:
		pies["llena"] = _que_quepa(["%s · COMPLÉTA%s Y SE ARMA" % [r, la],
			"%s · AL FINAL, SE ARMA" % r, "%s · SE ARMA" % r, r])
	if bool(_reglas.tocan.get(_rail_pie, false)):
		pies["armada"] = _que_quepa([r + " · LA TOCA", r])
	else:
		pies["armada"] = _que_quepa([r + " · NO LA TOCA", r])
	return pies

## El primero de `textos` que cabe debajo de la barra de la campana (el último,
## si no cabe ninguno).
func _que_quepa(textos: Array) -> String:
	for t: String in textos:
		if _cabe_en_el_pie(t):
			return t
	return str(textos[textos.size() - 1])

func _cabe_en_el_pie(texto: String) -> bool:
	if marcador == null or marcador._letra_rotulo == null:
		return true
	var lienzo: Vector2 = marcador.size
	if lienzo.x <= 0.0:
		lienzo = Vector2(960.0, 540.0)
	return marcador._ancho(marcador._letra_rotulo, Marcador.PEQ, texto) \
		<= marcador._ancho_esquina(lienzo) + 0.5

func _quien_la_toca() -> String:
	var tocan: Array[String] = []
	var no_tocan: Array[String] = []
	var nave := 0
	var abside := 0
	var tocan_nave := 0
	var tocan_abside := 0
	var grande := mesa as MesaGrande
	for r in mesa.rampas:
		if r.nombre in NO_SE_APUNTAN or r.nombre in tocan or r.nombre in no_tocan:
			continue
		var en_abside := grande != null and r.puntos.size() > 0 \
			and grande.zona_de(r.puntos[0]) == "abside"
		var toca := bool(_reglas.tocan.get(r.nombre, false))
		if en_abside:
			abside += 1
		else:
			nave += 1
		if toca:
			tocan.append(r.nombre)
			if en_abside:
				tocan_abside += 1
			else:
				tocan_nave += 1
		else:
			no_tocan.append(r.nombre)
	if no_tocan.is_empty():
		return _que_quepa(["EL PRÓXIMO RAÍL LA TOCA", "LA TOCA CUALQUIER RAÍL"])
	if tocan.is_empty():
		return _que_quepa(["NINGÚN RAÍL LA TOCA", "NO LA TOCA NINGUNO"])
	# Lo que cabe bajo la barra de la campana (150 del lienzo a 16:9) es poco: se
	# prueba lo más claro y, si no cabe, lo siguiente. Al final, cuántos la tocan.
	var cuantos := "LA TOCA 1 RAÍL" if tocan.size() == 1 else "LA TOCAN %d RAÍLES" % tocan.size()
	var textos: Array[String] = []
	if tocan_abside == 0 and tocan_nave == nave:
		textos.append("LA TOCA UN RAÍL DE LA NAVE")
		textos.append("LA TOCAN LOS DE LA NAVE")
	if tocan_nave == 0 and tocan_abside == abside:
		textos.append("LA TOCA UN RAÍL DEL ÁBSIDE")
		textos.append("LA TOCAN LOS DEL ÁBSIDE")
	# Si son pocos los que no la tocan, se dicen esos.
	if no_tocan.size() <= 2:
		var fuera := PackedStringArray()
		for n in no_tocan:
			fuera.append(_reglas_grande.rotulo(n))
		if fuera.size() == 1:
			textos.append("NO LA TOCA " + fuera[0])
		else:
			textos.append("NO LA TOCAN %s NI %s" % [fuera[0], fuera[1]])
	var nombres := PackedStringArray()
	for n in tocan:
		nombres.append(_reglas_grande.rotulo(n))
	if nombres.size() == 1:
		textos.append("LA TOCA " + nombres[0])
	else:
		textos.append("LA TOCA %s O %s" % [", ".join(nombres.slice(0, nombres.size() - 1)),
			nombres[nombres.size() - 1]])
	textos.append(cuantos)
	return _que_quepa(textos)

## LA PISTA DE ARMADA, escrita con los raíles que la tocan (los mismos que mira
## `_quien_la_toca`): si la tocan todos, la de siempre; si no la tocan uno o dos,
## se dicen esos; si son más, que no todos valen. Si no la toca ninguno, "" (no
## hay pista que dar).
func _texto_pista_armada() -> String:
	var tocan: Array[String] = []
	var no_tocan: Array[String] = []
	for r in mesa.rampas:
		if r.nombre in NO_SE_APUNTAN or r.nombre in tocan or r.nombre in no_tocan:
			continue
		if bool(_reglas.tocan.get(r.nombre, false)):
			tocan.append(r.nombre)
		else:
			no_tocan.append(r.nombre)
	if tocan.is_empty():
		return ""
	if no_tocan.is_empty():
		return PISTA_ARMADA
	# Por orden alfabético: la frase no cambia con el orden de los raíles en la mesa.
	var fuera: Array[String] = []
	for n in no_tocan:
		fuera.append(_reglas_grande.rotulo(n))
	fuera.sort()
	if fuera.size() == 1:
		return PISTA_ARMADA_PARTE + " · NO VALE " + fuera[0]
	if fuera.size() == 2:
		return PISTA_ARMADA_PARTE + " · NO VALEN %s NI %s" % [fuera[0], fuera[1]]
	return PISTA_ARMADA_PARTE + " · NO TODOS VALEN"

## La vela va en el panel plano de la prueba, y no en el candelero, con `vela_2d`
## o, mientras se juega y en la pausa (que es cuando el panel está en pantalla), en
## las vistas de la C en las que el candelero no tiene sitio.
func _vela_plana() -> bool:
	if _vela_2d:
		return true
	# En la portada y en el fin el candelero no tapa nada que se esté jugando: se
	# ve en todas las vistas (apagado en el fin).
	if _estado != Estado.JUGANDO and _estado != Estado.PAUSA:
		return false
	if _camara_grande != null and _camara_grande.fija:
		return false
	return VISTAS[vista] in VISTAS_SIN_SITIO

## La cifra grande a 0 y sin brillo, y la campana en reposo: lo que enseñaba la
## noche de antes no puede verse, ni bajando, al empezar otra ni en la portada.
func _marcador_de_cero() -> void:
	if marcador == null:
		return
	marcador.puntos = 0
	marcador._mostrado = 0.0
	marcador._brillo_puntos = 0.0
	marcador.carga = 0.0
	marcador.armada = false
	marcador.tocando = 0.0

func _refrescar_marcador() -> void:
	super._refrescar_marcador()
	if marcador == null:
		return
	if _estado != Estado.LIBRE:
		marcador.teclas_ayuda = TECLAS_NOCHE
	if not _pinta_noche():
		# Detrás de la portada la mesa juega sola: lo que sume no es repique, y su
		# campana es la de la mesa de siempre («COMPLETA UN RECORRIDO»), que aquí
		# no vale. El marcador enseña la campana de la noche, quieta y vacía.
		marcador.puntos = 0
		marcador.pies_campana = _pies_de_la_noche()
		marcador.carga = 0.0
		marcador.armada = false
		marcador.tocando = 0.0

# -------------------------------------------------------------------- el reloj

func _physics_process(delta: float) -> void:
	if _automatico and _tope_noche > 0.0 and _es_noche() and not _noche.terminada \
			and _noche.reloj >= _tope_noche:
		_reglas.apagar_ya()
	# La mesa de cripta (`mesa_cripta`): el lanzador y la bola nueva no tienen señal; se
	# mira si este paso ha soltado el lanzador o ha servido la bola que se pedía.
	var cargaba := mesa != null and mesa.cargando
	var pedia := _pide_bola
	super._physics_process(delta)
	if mesa != null and cargaba and not mesa.cargando:
		_golpe_mesa("lanzador", "lanzador")
	if pedia and not _pide_bola:
		_golpe_mesa("bola_nueva", "bola_nueva")
	_quitar_segundos_de_vela()

func _process(delta: float) -> void:
	super._process(delta)
	_quitar_segundos_de_vela()
	# La espera del aviso (la del cartel que retuvo o la de la portada que avisó al
	# llegar) corre con el reloj del juego.
	if _espera_en >= 0:
		_t_espera += delta
	# Y la de llegar a la portada (`[ayuda] espera_portada`), con el mismo reloj.
	if _estado == Estado.QUIEN:
		_t_portada += delta
	if _vista == null:
		return
	var plana := _vela_plana()
	if not plana:
		_vista.ocultar_cinta()
		_vista.ocultar_noche()
	elif _jugando() and str(_tramo.get("modo", "")) == "noche":
		# La cinta de la prueba dice «ESC: DEJARLO», y aquí ESC es la pausa.
		_vista.poner_cinta(_persona + " · " + str(_tramo["clave"]).replace("noche", "NOCHE "),
			_mmss(_t_tramo), "P o ESC: PAUSA")
	# UNO U OTRO: con la vela plana (`vela_2d`, o jugando o en la pausa en una
	# vista de la C en la que el candelero no tiene sitio), el panel plano de la
	# prueba y el candelero oculto entero (sin llama ni caja que preguntarle).
	if _mundo_n != null:
		_mundo_n.ver_candelero(not plana)
		# La luz del ÁBSIDE y el aro de la ESCALINATA. En la pausa se queda lo que hubiera.
		if _estado != Estado.PAUSA:
			_mundo_n.abside_ver = _que_aro()
	# Los destellos de la vela, siempre en el mismo sitio, encima del candelero.
	_mision_al_dia = false
	_vista.destellos_vela = _sitio_destellos()
	_correr_junto_vela(delta)
	if _alza > 0.0:
		_vista.destellos_vela = _base_avisos() - Vector2(0.0, _alza)
	# En la pausa el sonido también se para (y sigue donde iba al seguir).
	if _son != null:
		_son.pausar(_estado == Estado.PAUSA)
		# La llamada de la campana lista (`[sonido] cripta`): se le pregunta cada
		# fotograma cómo está la noche. En pausa no cuenta.
		_son.mirar_campana(_es_noche() and _noche.armada and not _noche.terminada,
			_noche.en_saque, _bola_arriba(), delta)
		# El aire de la sala y la llama (`mesa_cripta`): también se preguntan cada
		# fotograma. El aire, siempre (en la portada el sonido está mudo; con
		# `aire_calla_al_final`, no en el cartel del final); la llama, con la vela encendida.
		_son.mirar_sala(_aire_de_sala(), _es_noche() and _noche.encendida and not _noche.terminada)
	# El pie de la campana deja de nombrar el raíl un poco después de salir de él.
	if _rail_pie != "" and not _rail_dentro:
		_rail_t += delta
		if _rail_t >= PIE_RAIL_DURA:
			_olvidar_rail()
	# La bola esperando en el carril: si no se lanza, se dice cómo. Solo cuenta
	# mientras nadie carga el lanzador: quien mantiene ESPACIO ya sabe lanzar, y
	# al soltar sin lanzar se cuenta otra vez desde cero.
	var b := mesa.bolas[0]
	var esperando := b.viva and b.en_carril
	var cargando := mesa.cargando or mesa.carga_lanzador > 0.0
	if _es_noche() and esperando and not cargando:
		_t_en_saque += delta
		if _t_en_saque >= SAQUE_QUIETO:
			_pista(PISTA_LANZAR)
	elif _estado != Estado.PAUSA:
		_t_en_saque = 0.0
	# Y si la bola sale con la pista en pantalla, la pista se va: ya no hace falta.
	if not esperando and marcador != null and marcador._aviso_texto == PISTA_LANZAR:
		marcador.avisar("", ORO)
	# Las pistas, de una en una y con aire entre ellas.
	# (Con la guía, en la pausa no corre ni el aire ni la que se está leyendo: `marcador` suma lo mismo.)
	if _pistas_guia and _estado == Estado.PAUSA:
		if marcador != null:
			marcador._aviso_t -= delta
	else:
		_t_pista += delta
	if _estado == Estado.JUGANDO and not _pistas_cola.is_empty() and _t_pista >= ENTRE_PISTAS:
		var texto: String = _pistas_cola.pop_front()
		# La de ARMADA se escribe al enseñarla, con los raíles que la tocan ahora.
		var armada := _texto_pista_armada() if texto == PISTA_ARMADA else ""
		if texto == PISTA_ARMADA and not _noche.armada:
			# Esperando en la cola, la campana ya ha tocado: decir «ARMADA» ahora
			# sería mentira. Se guarda para la próxima vez que se arme.
			_pistas_dadas.erase(texto)
		elif texto == PISTA_ARMADA and armada == "":
			# Ningún raíl la toca: no hay nada que decir.
			pass
		elif texto == AVISO_ALBA and _noche.alba:
			# Esperando en la cola, ya ha amanecido (el mismo toque cumplió la
			# penúltima hora y la última, o la cola iba con retraso): «si cumples la
			# próxima hora, amanece» sería mentira. Se tira sin enseñarla: esta noche
			# ya no vuelve a valer.
			pass
		elif texto == PISTA_LANZAR and (not esperando or cargando):
			# Lo mismo con la de lanzar: si la bola ya ha salido, o se está cargando
			# el lanzador, se guarda para la próxima vez que espere en el carril.
			_pistas_dadas.erase(texto)
			_t_en_saque = 0.0
		else:
			_t_pista = 0.0
			if marcador != null:
				marcador.avisar(armada if texto == PISTA_ARMADA else texto, ORO)
	_correr_guia(delta)
	# La vela baja se oye cada pocos segundos (con `[sonido] cripta` y
	# `latido_en_saque` en false, no mientras la bola está en el saque).
	if _estado == Estado.JUGANDO and _noche.encendida and not _noche.terminada \
			and _noche.vela < _baja and not (_son != null and _son.latido_calla(_noche.en_saque)):
		_t_baja += delta
		if _t_baja >= CADA_VELA_BAJA:
			_t_baja = 0.0
			sonido.reproducir("vela_baja")
	else:
		_t_baja = CADA_VELA_BAJA
	# El fin: la sala a oscuras, después el cartel, y después las teclas.
	if _estado == Estado.FIN and _fin_corre:
		_t_fin += delta
		if not _fin_cartel and _t_fin >= _fin_apagado:
			_fin_cartel = true
			# El error, si lo hay, ya va en su párrafo: no se repite en el pie.
			_vista.mostrar_cartel(_fin_titulo, _fin_parrafos, OPCIONES_FIN, "")
			# Lo que este cartel dice del fichero: si el error ya va en su párrafo y el
			# fichero sigue igual, ENTER empieza a la primera; si no lleva ninguno, un
			# error nuevo retiene.
			_error_dicho = _fin_error
			_misiones_dicho = _fin_misiones
			if _automatico:
				print("UNA NOCHE: cartel de fin (%s)" % _fin_titulo)
		if _t_fin >= _fin_apagado + _fin_espera:
			_fin_corre = false

## ¿Pide la escena el aire de la sala? Siempre, salvo con `[sonido] aire_calla_al_final`
## (17-dic) y el cartel del final en pantalla (el de la noche acabada, con o sin aviso de
## error): entonces no, y el sonido lo funde. Al empezar otra noche el estado deja de ser
## FIN y el aire vuelve.
func _aire_de_sala() -> bool:
	return not (_son != null and _son.aire_calla_al_final and _estado == Estado.FIN and _fin_cartel)

## Sin `[pantalla] segundos_vela` no salen los «+N s» ni los «−N s» junto a la vela
## (la prueba de manos los saca sola y no tiene interruptor: aquí se quitan nada más
## nacer, al final de cada paso, antes de que se dibuje ninguno). «HORA n CUMPLIDA» y
## «ALBA» se quedan.
func _quitar_segundos_de_vela() -> void:
	if _segundos_vela or _vista == null or _vista._destellos.is_empty():
		return
	var quedan: Array[Dictionary] = []
	for dd: Dictionary in _vista._destellos:
		var texto := str(dd["texto"])
		if not (texto.begins_with("+") or texto.begins_with("−") or texto.begins_with("-")):
			quedan.append(dd)
	if quedan.size() != _vista._destellos.size():
		_vista._destellos = quedan

## Dónde empiezan los destellos de la vela, en el lienzo (el principio del texto y
## su línea base): a la derecha de la llama y con el texto entero por encima de la
## caja del candelero, que no cambia con la vela. `_dibujar_destellos` los hace
## subir y apila los seguidos hacia arriba: nunca bajan de aquí. Sin candelero (o
## escondido, con la vela plana), (-1, -1): donde siempre.
func _sitio_destellos() -> Vector2:
	if _mundo_n == null or _vista.size.x <= 0.0:
		return Vector2(-1.0, -1.0)
	var llama := _mundo_n.llama_en_pantalla()
	var caja := _mundo_n.candelero_en_pantalla()
	# Con el letrero de una mejora a la vista (`[mejoras] letrero`), por encima de él.
	var letrero := _caja_de(_letrero_a_la_vista())
	if llama.x < 0.0 or not caja.has_area():
		if letrero.has_area():
			return Vector2(PantallaPrueba.MARGEN, letrero.position.y - 14.0)
		return Vector2(-1.0, -1.0)
	# Lo que baja de la línea base la letra de los destellos, más su halo.
	var cuerpo := PantallaPrueba.GRA
	var bajo := 10.0
	if _vista._letra_cifra != null:
		bajo = _vista._letra_cifra.get_descent(cuerpo)
	bajo += float(maxi(int(cuerpo * 0.25), 2)) * 0.5
	var techo := caja.position.y * _vista.size.y
	if letrero.has_area():
		techo = letrero.position.y
	return Vector2(llama.x * _vista.size.x + DESTELLOS_SOBRE_LA_CAJA.x,
		techo - bajo - DESTELLOS_SOBRE_LA_CAJA.y)

## ¿Está la bola en el piso de arriba (el ÁBSIDE)? La que se mira es la más baja de
## las vivas, la que sigue la cámara.
func _bola_arriba() -> bool:
	var g := mesa as MesaGrande
	if g == null:
		return false
	var b := mesa.bola_en_peligro()
	return b != null and b.viva and g.zona_de(b.pos) == "abside"

func _anular_fin() -> void:
	_fin_corre = false
	_fin_cartel = false
	_t_fin = 0.0

# ------------------------------------------------------------------ las pistas

func _pista(texto: String, siempre: bool = false) -> void:
	if _pistas_dadas.has(texto):
		return
	if not siempre and not _con_pistas:
		return
	# Sin `[ayuda] pistas_campana`, o con la guía en su lugar, solo salen la de lanzar y el aviso
	# del alba.
	if (_pistas_guia or not _pistas_campana) and texto != PISTA_LANZAR and texto != AVISO_ALBA:
		return
	_pistas_dadas[texto] = true
	_pistas_cola.append(texto)

## Fuera la pista que haya en pantalla y las que esperaban turno.
func _quitar_pistas() -> void:
	_pistas_cola.clear()
	_guia_cola.clear()
	if marcador != null and marcador._aviso_texto != "":
		marcador.avisar("", ORO)

## LA GUÍA. Pide la pista `id`: sale cuando le toque, si aún es verdad. Una vez por noche cada una.
func _guia(id: String) -> void:
	if not _pistas_guia or not _con_pistas or not _es_noche() or _noche.terminada:
		return
	if not _guia_dadas.has(id) and not _guia_cola.has(id):
		_guia_cola[id] = 0.0

## Las que pide una campanada. UNA COSA NUEVA CADA VEZ: con mejoras, la primera es para la oferta, y
## el toque, las ánimas y la ESCALINATA esperan a las siguientes. En la hora de antes del alba no se
## pide la de la hora: habla su aviso. (Corre dentro del toque, antes de que se abra la oferta y de los
## segundos de la cera: por eso el texto de la hora se decide al enseñarlo.)
func _guia_del_toque(con_hora: bool, segundos: float) -> void:
	if not _pistas_guia:
		return
	var extra := 1 if _reglas.mejoras != null else 0
	if segundos > 0.0 and _noche.toques >= 1 + extra:
		_guia("toque")
	if con_hora:
		_guia_hora_vela = _noche.vela < _noche.vela_tope
		if _noche.horas_cumplidas < _noche.horas_alba - 1:
			_guia("hora")
	elif _animas_que_faltan() < ANIMAS and _noche.toques >= 2 + extra:
		_guia("animas")
	if _reglas.subir_vale > 1.0 and not _guia_subio and _noche.toques >= 3 + extra:
		_guia("escalinata")

## ¿Tiene que esperar, sin borrarse? Los sitios de las ofertas están abajo y desde arriba no se ven;
## con el ÁBSIDE encendido las luces de arriba son otras. La de la ESCALINATA, solo con su aro
## encendido. (Solo para letreros: ninguna regla lo lee.)
func _guia_espera(id: String) -> bool:
	if id == "oferta" or id == "oferta_otra":
		return _bola_arriba() or _reglas.abside_encendido
	return id == "escalinata" and not _guia_subio and _que_aro() != 1

## ¿Ha dejado de ser verdad la que se está leyendo? Solo cuatro mandan hacer algo que se puede acabar.
func _guia_ya_no() -> bool:
	match _guia_ahora:
		"lista":
			return _texto_guia("lista") == ""
		"oferta", "oferta_otra":
			return _texto_guia(_guia_ahora) == "" or _reglas.abside_encendido
		"hora":
			var m = _reglas.mejoras
			return _guia_dice.contains("ELIGES") and (m == null or m.encendidos.is_empty())
	return false

## El turno de la guía, detrás del de las pistas de siempre: la de lanzar y el aviso del alba van antes.
func _correr_guia(delta: float) -> void:
	if not _pistas_guia or not _con_pistas or _estado != Estado.JUGANDO:
		return
	if _guia_ahora != "" and _guia_ya_no():
		if marcador != null and marcador._aviso_texto == _guia_dice:
			marcador.avisar("", ORO)
		_guia_ahora = ""
	var m = _reglas.mejoras
	if m == null or m.encendidos.is_empty() or not m.cogidas.is_empty() or not _guia_dadas.has("oferta"):
		_guia_oferta_t = 0.0
	elif not _bola_arriba():
		_guia_oferta_t += delta
		if _guia_oferta_t >= GUIA_OFERTA_OTRA:
			_guia("oferta_otra")
	for id: String in _guia_cola.keys():
		_guia_cola[id] = float(_guia_cola[id]) + delta
		if float(_guia_cola[id]) > float(GUIA_CADUCA.get(id, INF)):
			_guia_cola.erase(id)
	if not _pistas_cola.is_empty() or _t_pista < GUIA_AIRE:
		return
	for id: String in GUIA_ORDEN:
		if not _guia_cola.has(id) or _guia_espera(id):
			continue
		var texto := _texto_guia(id)
		# Salga o no: si no es verdad, su suceso la volverá a pedir.
		_guia_cola.erase(id)
		if texto == "":
			continue
		_guia_dadas[id] = true
		_guia_ahora = id
		_guia_dice = texto
		# Los 15 s de la oferta «otra vez» cuentan desde la última que ha salido, sea la que sea.
		_guia_oferta_t = 0.0
		_t_pista = 0.0
		if marcador != null:
			marcador.avisar(texto, ORO)
		return

## Lo que dice cada una con la noche como está AHORA; "" si ya no es verdad.
func _texto_guia(id: String) -> String:
	var m = _reglas.mejoras
	match id:
		"oferta":
			if m == null or m.encendidos.is_empty():
				return ""
			if m.encendidos.size() == 1:
				return "COMPLETA EL SITIO CON LUZ Y GANAS UNA MEJORA"
			return "ELIGE UNA MEJORA CON LA BOLA: LAS OTRAS SE APAGAN"
		"lista":
			var quien := _texto_pista_armada()
			if not _noche.armada or quien == "":
				return ""
			if bool(_num.dame("sala", "bocas_arden", true)):
				return "CAMPANA LISTA: ENTRA POR UNA FLECHA QUE ARDE"
			return quien
		"hora":
			# Los segundos de la cera entran siempre (la vela crece); los de la hora, solo si cabían.
			var da_vela: bool = _reglas.despiertos.has("regalo") or (_guia_hora_vela and _noche.regalo_hora > 0.0)
			# Con la primera oferta aún abierta, la de la hora espera en cola y no se enciende nada.
			var otra: bool = m != null and m.ofertas_en_cola == 0 and not m.cogidas.is_empty() and m.encendidos.size() >= 2
			if da_vela and otra:
				return "HORA CUMPLIDA: TE DA VELA Y ELIGES OTRA MEJORA"
			if da_vela:
				return "HORA CUMPLIDA: TE DA MÁS VELA"
			if otra:
				return "HORA CUMPLIDA: ELIGES OTRA MEJORA"
		"toque":
			return "LA CAMPANA HA CAMBIADO TU REPIQUE POR VELA"
		"bola":
			# Con «PIERDES MEDIO REPIQUE» ya escrito encima del número, aquí no se repite.
			if _noche.derrame > 0.0 and not (m != null and m.tiene("cuenco")) and not (_mas_claro and _derrame_visible):
				return "PERDER LA BOLA QUITA REPIQUE Y QUEMA VELA"
			return PISTA_BOLA
		"repique":
			if _noche.repique <= 0.0:
				return ""
			# Con el panel plano de la vela, el número más grande es el de sus segundos.
			if _vela_plana():
				return "CADA GOLPE SUMA REPIQUE"
			return "CADA GOLPE SUMA REPIQUE: EL NÚMERO GRANDE"
		"carga":
			if _noche.armada:
				return ""
			if bool(_num.dame("sala", "disco", true)):
				return "LOS RAÍLES LLENAN LA CAMPANA: EL CÍRCULO DEL SUELO"
			return PISTA_CARGA
		"animas":
			if _animas_que_faltan() >= ANIMAS:
				return ""
			if _vela_plana():
				return "CON %d ÁNIMAS CUMPLES UNA HORA" % ANIMAS
			return "%d LLAMAS AZULES (ÁNIMAS) CUMPLEN UNA HORA" % ANIMAS
		"oferta_otra":
			if m != null and not m.encendidos.is_empty() and m.cogidas.is_empty():
				return "COMPLETA UN SITIO CON LUZ Y TE LLEVAS SU MEJORA"
		"escalinata":
			var vale := _reglas.subir_vale
			var cifra := MejorasNoche._cifra(vale)
			if _guia_subio or cifra == "1":
				return ""
			var cuanto := "×" + cifra
			if is_equal_approx(vale, 2.0):
				cuanto = "DOBLE"
			elif is_equal_approx(vale, 3.0):
				cuanto = "TRIPLE"
			return "ARRIBA VALE %s SI SUBES POR LA ESCALINATA" % cuanto
		"cera":
			var l = _reglas.libro
			if l == null:
				return ""
			# Si dejándola a medias se pierde, no se promete que se queda.
			if not l.cobra(false):
				return "CADA HORA CUMPLIDA TE DA CERA"
			if _reglas.con_despertares and _reglas.despiertos_con(_reglas.cera_inicio + l.cera_noche).size() > _reglas.despiertos.size():
				return "LA CERA QUE GANAS AYUDA EN LA PRÓXIMA NOCHE"
			return "CADA HORA DA CERA, QUE SE QUEDA PARA SIEMPRE"
	return ""

func _noches_de(persona: String) -> int:
	var personas: Dictionary = _records.get("personas", {})
	var p: Dictionary = personas.get(persona, {})
	return int(p.get("noches", 0))

# ------------------------------------------------------------------ el flujo

## LA PORTADA. Detrás, la mesa juega sola, en silencio y sin criaturas.
func _ir_a_quien() -> void:
	# La espera que corría en el cartel de antes (la de un cartel de fin que retuvo,
	# si se llega con ESC): la portada se la puede llevar (`_espera_de_la_portada`).
	var espera_antes := _espera_en
	var t_antes := _t_espera
	_estado = Estado.QUIEN
	_espera_en = -1
	# Se llega a la portada: su espera al llegar (`[ayuda] espera_portada`) cuenta desde aquí.
	_t_portada = 0.0
	_sesion = ""
	_anular_fin()
	_pistas_cola.clear()
	_guia_cola.clear()
	_releer()
	# Los números recién leídos, también a las reglas: el candelero de la portada y su
	# texto (`{hora}`) dicen lo mismo. Con un error, los últimos buenos; sin ellos, nada.
	_aplicar_numeros()
	# Si la portada va a esperar se mira AQUÍ, recién releído el fichero y antes de
	# pintarla: al pintarla, su error queda apuntado como dicho.
	var espera := _espera_de_la_portada(espera_antes, t_antes)
	_records = _leer_records()
	# La noche, como antes de empezar: el candelero, apagado.
	_reglas.reiniciar()
	# Con libro, las misiones y las velas de quien jugó la última vez (la de «JUGAR COMO…»).
	if _reglas.libro != null or _cera_puesta:
		_abrir_libro(_ultima_persona())
		# Lo que despierte su cera es de la noche: aquí la campana y el candelero, vacíos.
		_reglas.dormir()
	_carga_antes = 0.0
	_armada_antes = false
	_fondo_jugando_solo()
	if _son != null:
		# Lo que estuviera sonando (una hora a medio dar, la vela) se corta: la
		# portada es callada.
		_son.mudo = true
		_son.callar_todo()
	_quitar_pistas()
	_quitar_junto_vela()
	_olvidar_rail()
	_soga_en = ""
	_t_en_saque = 0.0
	if _mundo_n != null:
		_mundo_n.reiniciar_noche()
	# La portada es para otra persona: la cámara vuelve a SEGUIMIENTO, sin enseñar
	# su rótulo (no ha pulsado nadie la C). OTRA NOCHE, en cambio, la conserva.
	vista = 0
	if _camara_grande != null:
		_camara_grande.fija = false
	_refrescar_marcador()
	if marcador != null:
		marcador._vista_t = 99.0
	_marcador_de_cero()
	_vista.ocultar_cinta()
	_vista.ocultar_noche()
	_mostrar_portada()
	# La portada que enseña al llegar un error sin leer espera como si acabara de
	# retener (con ESC y la tecla de quien juega seguidas, el error habría estado un
	# fotograma en pantalla); la que se lleva la espera a medias del cartel de fin,
	# lo que a esa le quedaba.
	if espera >= 0.0:
		_espera_en = Estado.QUIEN
		_t_espera = espera

func _mostrar_portada() -> void:
	_portada_falta = ""
	var horas_alba := int(_num.dame("horas", "horas_alba", float(_noche.horas_alba)))
	# Lo primero, el texto de `portada.txt` (el gesto y la meta, con la hora del alba).
	var parrafos := _portada_parrafos(horas_alba)
	# Con `[ayuda] mejores_de_ahora`, solo las noches con la huella de ahora (si los
	# récords se leyeron sin ellas, ninguna: mejor nada que mezclar). La ENTER de abajo
	# («JUGAR COMO…») sale de todas, como siempre.
	var personas: Dictionary = _records.get("personas_ahora", {}) if _mejores_de_ahora \
		else _records.get("personas", {})
	var orden: Array[String] = []
	for n in _nombres:
		if personas.has(n):
			orden.append(n)
	var otras: Array = personas.keys()
	otras.sort()
	for n: String in otras:
		if n not in orden:
			orden.append(n)
	for n in orden:
		var p: Dictionary = personas[n]
		var h := int(p.get("mejor_horas", 0))
		parrafos.append("%s · %s · %s" % [n, _horas_rotulo(h), _duracion(float(p.get("mejor_segundos", 0.0)))])
	# Las misiones, si no hay antes otra cosa que arreglar (con el error de los números y ellas
	# el cartel no cabe).
	if _error_cfg == "":
		parrafos.append_array(_portada_libro(_ultima_persona()))
	# El error se dice UNA vez, en su párrafo; el pie dice qué hacer.
	var pie := ""
	if not _hay_numeros():
		parrafos.append("No se puede jugar: el fichero de números tiene un error. %s" % _error_cfg)
		pie = _pie_error()
	else:
		parrafos.append(INSTRUCCIONES)
		if _error_cfg != "":
			parrafos.append((ERROR_CON_BUENOS if _error_misiones == "" else ERROR_LOS_DOS) % _error_cfg)
			pie = _pie_error()
	var opciones := [["D", _nombres[0]], ["F", _nombres[1]],
		["O", "INVITADO (OTRA PERSONA)"], ["ENTER", "JUGAR COMO %s" % _ultima_persona()]]
	# Lo que falta de cera es lo primero que sobra: si con ello no cabe, sin ello.
	if _portada_falta != "" and not _cabe("UNA NOCHE", parrafos, opciones, pie):
		for i in parrafos.size():
			parrafos[i] = parrafos[i].trim_suffix("\n" + _portada_falta)
	_vista.mostrar_cartel("UNA NOCHE", parrafos, opciones, pie)
	# En sus dos formas (sin números buenos o con ellos), la portada enseña el error
	# que haya: desde aquí, quien juega lo tiene delante.
	_error_dicho = _error_cfg
	_misiones_dicho = _dice_misiones()

func _ultima_persona() -> String:
	var u := str(_records.get("ultima", ""))
	return u if u != "" else _nombres[0]

## No hay menú de modos: elegir quién juega empieza la noche.
func _ir_a_que() -> void:
	if not _hay_numeros():
		_releer()
		if not _hay_numeros():
			_ir_a_quien()
			return
	if _records.is_empty():
		_records = _leer_records()
	_empezar_sesion("noche")
	_empezar_tramo()

func _empezar_sesion(sesion: String) -> void:
	if sesion == "noche":
		_releer()
		_aplicar_numeros()
	super._empezar_sesion(sesion)

## Lo de la prueba sin enseñar cartel: la noche empieza sin más.
func _ir_a_antes() -> void:
	_tramo = _tramos[_i_tramo]
	_estado = Estado.ANTES
	_preparar_mesa()
	_vista.ocultar_cinta()
	_vista.ocultar_noche()

func _abrir_registro() -> void:
	var huella := _num.huella()
	_cabecera["juego"] = "una_noche"
	_cabecera["huella"] = huella
	_cabecera["numeros"] = _num.ruta
	var n := _reglas.cabecera()
	for clave: String in n:
		_cabecera[clave] = n[clave]
	_cabecera["subida_precio"] = _k
	if _automatico and _tope_noche > 0.0:
		_cabecera["tope_noche"] = _tope_noche
	_huella_sesion = huella
	super._abrir_registro()

func _preparar_mesa() -> void:
	_aplicar_numeros()
	super._preparar_mesa()
	_abrir_libro(_persona)
	# LA NOCHE EMPIEZA CON LA CÁMARA EN LA NAVE. Lo de la cámara venía de lo que
	# hubiera hecho la mesa sola detrás de la portada (o de la noche de antes), y
	# con la bola en el carril la cámara del ábside no pide nada (`pedido` da −1):
	# se quedaba arriba. Se pone como si la bola acabara de salir.
	_camara_grande.alta = 0.0
	_camara_grande.objetivo = 0.0
	_cam_t = 1.0
	_cam_x = 0.0
	if _mundo_n != null:
		_mundo_n.reiniciar_noche()
	if _son != null:
		_son.mudo = false
		_son.callar_todo()
		# Con `[sonido] primera_bola_suena` (17-dic), la primera bola de la noche (la sirve
		# `super._preparar_mesa()`, sin pasar por `_pide_bola`) suena como las demás.
		if _son.primera_bola_suena:
			_golpe_mesa("bola_nueva", "bola_nueva")
	_anular_fin()
	_pistas_dadas.clear()
	_guia_dadas.clear()
	_guia_cola.clear()
	_guia_oferta_t = 0.0
	_guia_ahora = ""
	_guia_dice = ""
	_guia_subio = false
	_guia_hora_vela = false
	_quitar_pistas()
	_quitar_junto_vela()
	if _reglas.libro != null and _libro_linea:
		_crear_junto_vela()
	_poner_letrero_despierto()
	_olvidar_rail()
	_soga_en = ""
	_t_en_saque = 0.0
	_t_pista = ENTRE_PISTAS
	# Quien juega como INVITADO puede ser cada vez otra persona: siempre con pistas.
	_con_pistas = _pistas_noches > 0 and (_persona == "INVITADO" \
		or _noches_de(_persona) < _pistas_noches)
	_carga_antes = _noche.carga
	_armada_antes = _noche.armada
	_hora_en_toque = false
	_t_baja = CADA_VELA_BAJA
	_marcador_de_cero()

func _acabar_tramo(motivo: String) -> void:
	# El libro cobra lo que estuviera cumplido ANTES de cerrarse la grabación.
	_reglas.dejar()
	# Con `[fin] cuenta_mejoras` o con libro, dejar la noche desde la pausa pasa por un cartel
	# corto antes de la portada (`_cerrar_sesion`, que se llama dentro de `super`).
	_dejando = (_cuenta_mejoras or _reglas.libro != null) and motivo == "abandono" \
		and _es_noche() and not _automatico
	super._acabar_tramo(motivo)
	_dejando = false
	_quitar_junto_vela()
	# LAS MEJORAS: acabe como acabe la noche (vela, alba, dejada, tiempo), no queda
	# ningún sitio encendido ni oferta en cola. Sin mejoras no hace nada.
	if _reglas.mejoras != null:
		_reglas.mejoras.cerrar()
		if _mundo_n != null and _mundo_n._mejoras != null:
			_mundo_n._mejoras.call("olvidar_filas")
	# La campana grande voltea mientras le quede descarga, y en el cartel del final la
	# mesa ya no avanza: sin esto se quedaría volteando para siempre. Se pone a 0 a pelo
	# (no `cortar_descarga()`, que emite y apuntaría en la grabación) y el péndulo se
	# amortigua solo. Va AQUÍ, después de apuntar n_fin y tramo_fin, y no al apagarse la
	# vela: la última columna de esos dos renglones dice si la campana aún sonaba, y la
	# grabación tiene que salir como anoche.
	if motivo == "vela":
		mesa.descarga_restante = 0.0
	if motivo != "vela" or _estado != Estado.FIN:
		return
	# La sala a oscuras un momento; el cartel, después (`_process`).
	_vista.ocultar_cartel()
	_preparar_fin()
	if _automatico:
		# Sin manos el cartel no llega a salir (la prueba sigue sola a los 0,4 s): se
		# dice aquí lo que habría dicho, para compararlo con la hoja.
		print("UNA NOCHE: fin preparado · %s · %s" % [_fin_titulo, " | ".join(_fin_parrafos)])
	_fin_corre = true
	_fin_cartel = false
	_t_fin = 0.0

## LO QUE HA SIDO LA NOCHE, en párrafos: lo que duró, las horas (y las ánimas que
## faltaban), los toques y, con `[fin] cuenta_mejoras`, las mejoras. Lo dicen el cartel del
## final y el corto de dejar la noche. No cambia nada: solo mira.
func _parrafos_de_la_noche() -> PackedStringArray:
	var h := _noche.horas_cumplidas
	var segundos := _noche.reloj
	var p := PackedStringArray(["La noche duró %s." % _duracion(segundos)])
	if _noche.alba:
		var de_mas := h - _noche.horas_alba
		# Con el alba en la primera hora, «las 1 horas» no se dice: «la primera hora».
		var cumplidas := "la primera hora" if _noche.horas_alba == 1 \
			else "las %d horas" % _noche.horas_alba
		if de_mas > 0:
			p.append("Cumpliste %s y %d más." % [cumplidas, de_mas])
		else:
			p.append("Cumpliste %s." % cumplidas)
	else:
		# Las ánimas que faltaban, solo si llegó a encender alguna (con las seis
		# por encender, decir «te faltaron 6 de 6» no dice nada).
		var faltan := _animas_que_faltan()
		var falta := ("Te faltó 1 ánima de %d" % ANIMAS) if faltan == 1 \
			else ("Te faltaron %d de %d ánimas" % [faltan, ANIMAS])
		var para := "para la %s." % _ordinal(h + 1)
		if h == 0:
			if faltan >= ANIMAS:
				p.append("No cumpliste ninguna hora ni llegaste a encender ninguna ánima.")
			else:
				p.append("No cumpliste ninguna hora. %s %s" % [falta, para])
		elif faltan >= ANIMAS:
			p.append("Cumpliste %s." % _horas_texto(h))
		else:
			p.append("Cumpliste %s. %s %s" % [_horas_texto(h), falta, para])
	var toques := _noche.toques
	var mayor := int(round(_reglas.mayor_toque_s))
	if toques == 0:
		p.append("La campana no llegó a tocar.")
	elif toques == 1:
		p.append("La campana tocó 1 vez. El toque dio %d s de vela." % mayor)
	else:
		p.append("La campana tocó %d veces. El toque más grande dio %d s de vela." % [toques, mayor])
	if _cuenta_mejoras:
		var mejoras := _parrafo_mejoras()
		if mejoras != "":
			p.append(mejoras)
	return p

## Las mejoras de la noche, para los dos carteles: las que cogiste y las que se quedaron sin
## coger, por su nombre. "" sin mejoras esta noche (apagadas, o ninguna sale en las ofertas).
func _parrafo_mejoras() -> String:
	var m = _reglas.mejoras
	if m == null:
		return ""
	var cogidas := PackedStringArray()
	for x: String in m.cogidas:
		cogidas.append(MejorasNoche.nombre_de(x))
	var quedan := PackedStringArray()
	for x: String in m.sin_coger():
		quedan.append(MejorasNoche.nombre_de(x))
	if cogidas.is_empty() and quedan.is_empty():
		return ""
	var sin_coger := "" if quedan.is_empty() else " Sin coger: %s." % _lista(quedan)
	if cogidas.is_empty():
		if m.ofertas_hechas == 0:
			return "No cogiste ninguna mejora: se encienden con la primera campanada."
		return "No cogiste ninguna mejora." + sin_coger
	if cogidas.size() == 1:
		return "Cogiste 1 mejora: %s.%s" % [cogidas[0], sin_coger]
	return "Cogiste %d mejoras: %s.%s" % [cogidas.size(), _lista(cogidas), sin_coger]

## «A», «A y B», «A, B y C».
func _lista(cosas: PackedStringArray) -> String:
	if cosas.size() < 2:
		return "".join(cosas)
	return "%s y %s" % [", ".join(cosas.slice(0, cosas.size() - 1)), cosas[cosas.size() - 1]]

## EL CARTEL CORTO AL DEJAR LA NOCHE (`[fin] cuenta_mejoras`): lo mismo que diría el del
## final, sin mejores noches (una noche dejada no cuenta). La grabación ya está cerrada, igual
## que sin este cartel. Es un cartel de fin más: la mesa parada, las teclas sordas durante
## `[fin] espera` (quien aporrea ESC no se lo salta) y ESC, a la portada. ENTER hace lo mismo:
## sin grabación abierta no hay otra noche que empezar desde aquí (`_seguir`).
func _mostrar_dejada() -> void:
	_estado = Estado.FIN
	_quitar_pistas()
	_olvidar_rail()
	_soga_en = ""
	if _son != null:
		_son.callar_todo()
	# La campana grande, que no se quede volteando con la mesa parada (como en el final).
	mesa.descarga_restante = 0.0
	_fin_cartel = true
	_fin_corre = true
	_t_fin = _fin_apagado
	var p := _parrafos_de_la_noche()
	p.append(DEJADA_NO_CUENTA)
	p.append_array(_parrafos_libro(false))
	# Este cartel no dice el error de los números (lo dirá la portada): el de las misiones, entero.
	_misiones_dicho = "" if _error_misiones == "" else ERROR_MISIONES % _error_misiones
	var opciones := [["ESC", "PORTADA"]]
	_vista.mostrar_cartel(TITULO_DEJADA, _fin_que_quepa(TITULO_DEJADA, _con_error(p, _misiones_dicho, ""), opciones, ""),
		opciones, "")

## Los textos del cartel de fin, con la noche ya acabada. Y la noche, a los récords.
func _preparar_fin() -> void:
	var h := _noche.horas_cumplidas
	var segundos := _noche.reloj
	_fin_titulo = "VISTE EL ALBA" if _noche.alba else "LA VELA SE APAGA"
	var p := _parrafos_de_la_noche()
	if not _automatico:
		var personas: Dictionary = _records.get("personas", {})
		if not _records.has("personas"):
			_records["personas"] = personas
		var previo: Dictionary = personas.get(_persona, {})
		# INVITADO puede ser cada vez otra persona: su récord no es «tuyo».
		var invitado := _persona == "INVITADO"
		if Records.es_mejor(h, segundos, previo):
			p.append("NUEVA MEJOR NOCHE DE UN INVITADO" if invitado else "NUEVA MEJOR NOCHE")
		else:
			var mh := int(previo["mejor_horas"])
			p.append("%s: %s, %s." % ["La mejor noche de un invitado" if invitado else "Tu mejor noche",
				"ninguna hora" if mh <= 0 else _horas_texto(mh),
				_duracion(float(previo["mejor_segundos"]))])
		# La noche cuenta ya, para la portada y para las pistas.
		if previo.is_empty():
			previo = {"noches": 0, "mejor_horas": 0, "mejor_segundos": 0.0, "alba": false}
			personas[_persona] = previo
		if Records.es_mejor(h, segundos, previo):
			previo["mejor_horas"] = h
			previo["mejor_segundos"] = segundos
		previo["noches"] = int(previo["noches"]) + 1
		previo["alba"] = bool(previo["alba"]) or _noche.alba
		_records["ultima"] = _persona
	p.append_array(_parrafos_libro(true))
	# El error, si lo hay, en su párrafo del final; los de la noche se guardan sin él.
	_fin_parrafos_noche = p
	_fin_error = _error_cfg
	_fin_misiones = _dice_misiones()
	_fin_parrafos = _fin_que_quepa(_fin_titulo, _con_error(p, _fin_misiones, _fin_error), OPCIONES_FIN, "")

## Las ánimas que faltaban para la hora siguiente, contadas como se ven.
func _animas_que_faltan() -> int:
	var parte := _noche.animas / maxf(_noche.animas_por_hora, 0.001)
	return clampi(int(ceil(float(ANIMAS) * (1.0 - parte) - 1.0e-6)), 1, ANIMAS)

## ENTER en un cartel. En el de fin: otra noche en el mismo fichero o, si los
## números han cambiado, en uno nuevo (la cabecera de un fichero vale para todo él).
##
## Si el fichero de números (o el de las misiones) tiene un error que el cartel de fin no
## enseña, la noche no empieza: el cartel lo enseña (`_fin_con_error`) y espera otra ENTER, que solo
## vale pasada su espera sin pulsar (`_tecla_tragada`).
func _seguir() -> void:
	if _estado == Estado.FIN:
		# Solo retiene el cartel de fin de la noche, el que ya está en pantalla (no el
		# de «no se puede guardar», que no graba ni dice nada del fichero).
		var cartel_de_fin := _fin_cartel
		_anular_fin()
		if _sesion == "noche" and _grab.abierta():
			_releer()
			if cartel_de_fin and _error_por_decir():
				_fin_con_error()
				# Ha retenido: las ENTER seguidas de quien aporrea no pasan de aquí.
				_abrir_espera()
				return
			if _hay_numeros() and _num.huella() != _huella_sesion:
				if _automatico:
					_noches_auto -= 1
					if _noches_auto <= 0:
						_cerrar_sesion()
						return
				_grab.cerrar()
				_empezar_sesion("noche")
				_empezar_tramo()
				return
	super._seguir()

## EL CARTEL DE FIN, OTRA VEZ, CON EL ERROR DEL FICHERO. Se ha pedido otra noche y el
## fichero de números tiene un error que el cartel no enseñaba: empezarla sería
## jugar con los números de antes creyendo que valen los nuevos. Se vuelve a pintar
## el mismo cartel (título, párrafos de la noche y opciones) con el error en su
## párrafo del final, uno solo (el de antes, si lo había, se quita), y un pie que
## dice qué hacer. Sigue siendo un cartel de fin con las teclas admitidas (ESC va a
## la portada en cualquier momento), pero se traga las ENTER hasta que pasa su
## espera sin pulsar (`_tecla_tragada`; la abre `_seguir`). La primera ENTER de
## después, con el fichero igual, empieza con los números de antes, a sabiendas; con
## el fichero arreglado, con los nuevos; con otro error, se vuelve a pintar con ese.
func _fin_con_error() -> void:
	_fin_error = _error_cfg
	_fin_misiones = _dice_misiones()
	_fin_corre = false
	_fin_cartel = true
	var pie := PIE_ERROR_FIN
	if _fin_misiones != "":
		pie = PIE_LOS_DOS_FIN if _fin_error != "" else ""
	_fin_parrafos = _fin_que_quepa(_fin_titulo, _con_error(_fin_parrafos_noche, _fin_misiones, _fin_error), OPCIONES_FIN, pie)
	_vista.mostrar_cartel(_fin_titulo, _fin_parrafos, OPCIONES_FIN, pie)
	_error_dicho = _fin_error
	_misiones_dicho = _fin_misiones

## LA PAUSA, con lo que pasa si se deja la noche dicho debajo.
func _pausar() -> void:
	super._pausar()
	if _estado != Estado.PAUSA:
		return
	var deja := "DEJAR LA NOCHE — Si la dejas, vuelves a la portada y esta noche no cuenta para tu mejor noche."
	if _reglas.libro != null and not _reglas.libro.cobra(false):
		deja += " También pierdes su cera y su misión."
	var opciones := [["ENTER", "SEGUIR"], ["ESC", deja]]
	# Lo que despierta la cera, solo si cabe CON TODO lo demás: entero o, si no, sin lo que viene
	# después. Si no cabe, no sale, y lo de abajo es lo de siempre.
	# «Llevas 1 de 3» (`mas_claro`) alarga los renglones de las misiones, y alguno pide otro más: si con
	# eso no cabe todo, las misiones van como siempre. Así no echa a nada.
	if _pausa_explica and _reglas.con_despertares:
		for con_lo_siguiente: bool in [true, false]:
			var despierta := _pausa_despertares(con_lo_siguiente)
			for llevas: bool in [true, false]:
				var con_todo := _pausa_parrafos(true, true, despierta, llevas)
				if despierta != "" and _cabe("EN PAUSA", con_todo, opciones, ""):
					_vista.mostrar_cartel("EN PAUSA", con_todo, opciones, "")
					return
	var parrafos := PackedStringArray()
	# Si no cabe todo se quita LO MENOS que haga falta: primero solo quién enciende las ánimas; si ni
	# así cabe, eso vuelve y se quita solo qué es el repique; y si tampoco, las dos cosas.
	for que: Array in [[true, true, true], [true, true, false], [false, true, false], [true, false, false], [false, false, false]]:
		parrafos = _pausa_parrafos(bool(que[0]), bool(que[1]), "", bool(que[2]))
		if not _pausa_explica or _cabe("EN PAUSA", parrafos, opciones, ""):
			break
	_vista.mostrar_cartel("EN PAUSA", parrafos, opciones, "")

## Los párrafos de la pausa. `quien` y `repique`, como en `_pausa_como_vas`; `despierta`, lo de la
## cera ("" nada), detrás de las misiones; `llevas`, como en `_pausa_libro`.
func _pausa_parrafos(quien: bool, repique: bool, despierta: String = "", llevas: bool = true) -> PackedStringArray:
	var p := PackedStringArray(["La vela y la mesa están paradas."])
	p.append_array(_pausa_libro(llevas))
	if despierta != "":
		p.append(despierta)
	if _pausa_explica:
		p.append_array(_pausa_como_vas(quien, repique))
	return p

## LO QUE DESPIERTA LA CERA, en la pausa: lo que está despierto esta noche y, con
## `con_lo_siguiente`, lo que la de hoy despertará la próxima y la que falta para el siguiente.
## "" si no hay nada que decir.
func _pausa_despertares(con_lo_siguiente: bool) -> String:
	var l = _reglas.libro
	if l == null:
		return ""
	var t := PackedStringArray()
	var hay: bool = not _reglas.despiertos.is_empty()
	if hay:
		t.append("La cera ha despertado: %s." % _que_despierta(_reglas.despiertos).to_lower())
	if con_lo_siguiente:
		var con: int = _reglas.cera_inicio + l.cera_noche
		var nuevos := _despiertan_con(con)
		if not nuevos.is_empty():
			t.append(("La próxima noche, además: %s." if hay else "La próxima noche: %s.") % _que_despierta(nuevos).to_lower())
		var falta := _falta_de_cera(con)
		if falta != "":
			t.append(_en_frase(falta) + ".")
	return " ".join(t)

## QUÉ ES EL REPIQUE, en dos renglones como mucho y con la regla de esta noche: lo que se va al
## perder la bola es `[campana] derrame`, y nada si el CUENCO está lleno. «(el número grande)» lo es
## con el candelero: con el panel plano de la vela el número más grande es el de sus segundos, y ahí
## no se dice (el repique lleva su rótulo debajo).
func _que_es_el_repique() -> String:
	var t := "El repique%s lo sumas con cada golpe. Al tocar la campana se convierte en vela" % (
		"" if _vela_plana() else " (el número grande)")
	var d := _noche.derrame
	if d <= 0.0:
		return t + "."
	if _reglas.mejoras != null and _reglas.mejoras.cuenco_lleno:
		return t + "; si pierdes la bola, el cuenco te lo guarda."
	return t + "; si pierdes la bola, se va %s." % _cuanto_se_va()

## Lo que se lee encima del repique al perder la bola (`[sala] derrame_visible`).
func _texto_perdida() -> String:
	if _mas_claro:
		return PIERDES[_cuanto_se_va()]
	return BOLA_PERDIDA % _cuanto_se_va().to_upper()

## Qué parte del repique se lleva una bola perdida, en llano (`[campana] derrame`). Lo dicen con
## la misma palabra la pausa y el letrero de la bola perdida.
func _cuanto_se_va() -> String:
	var d := _noche.derrame
	return "la mitad" if is_equal_approx(d, 0.5) else ("todo" if d >= 1.0 else "una parte")

## CÓMO VAS (`[ayuda] pausa_explica`): las mejoras que llevas y qué hace cada una (un renglón
## por mejora; nada si esta noche no hay), qué es el repique (`repique`), lo que falta para la
## hora (y con `quien`, quién enciende las ánimas) y qué toca ahora.
func _pausa_como_vas(quien: bool = true, repique: bool = true) -> PackedStringArray:
	var p := PackedStringArray()
	var m = _reglas.mejoras
	if m != null:
		if not m.cogidas.is_empty():
			var renglones := PackedStringArray(["Llevas 1 mejora:" if m.cogidas.size() == 1
				else "Llevas %d mejoras:" % m.cogidas.size()])
			for x: String in m.cogidas:
				# La frase es la de siempre, en minúsculas: aquí van varias seguidas.
				var frase: String = m.frase_de(x)
				renglones.append("%s · %s" % [MejorasNoche.nombre_de(x), frase.left(1) + frase.substr(1).to_lower()])
			p.append("\n".join(renglones))
		elif not m.quedan().is_empty():
			p.append("Todavía no llevas ninguna mejora." if m.ofertas_hechas > 0
				else "Todavía no llevas ninguna mejora: se encienden con la primera campanada.")
	if repique:
		p.append(_que_es_el_repique())
	var faltan := _animas_que_faltan()
	var cuantas := "faltan las %d ánimas" % ANIMAS
	if faltan < ANIMAS:
		cuantas = "%s de las %d ánimas" % ["falta 1" if faltan == 1 else "faltan %d" % faltan, ANIMAS]
	var hora := "Para la %s hora %s%s%s." % [_ordinal(_noche.horas_cumplidas + 1), cuantas,
		# Con el panel plano de la vela no hay candelero: ni llamas azules que mirar.
		"" if _vela_plana() else " (las llamas azules)",
		(": la enciende la campana" if faltan == 1 else ": las enciende la campana") if quien else ""]
	p.append(("Ya has visto el alba. " if _noche.alba else "") + hora)
	p.append(_que_toca_ahora())
	return p

## QUÉ TOCA AHORA, en una frase. Primero la campana lista (es lo que da vela), después la
## mejora encendida, y si no, llenar la campana (o esperar a que calle, si está sonando).
func _que_toca_ahora() -> String:
	if _noche.armada and _texto_pista_armada() != "":
		return TOCA_LISTA if bool(_num.dame("sala", "bocas_arden", true)) else TOCA_LISTA_SIN_ARDER
	var m = _reglas.mejoras
	if m != null and not m.encendidos.is_empty():
		if _reglas.abside_encendido:
			return TOCA_OFERTA_UNA_ABAJO if m.encendidos.size() == 1 else TOCA_OFERTA_ABAJO
		return TOCA_OFERTA_UNA if m.encendidos.size() == 1 else TOCA_OFERTA
	if _noche.estado_campana() == "LLENA":
		return TOCA_LLENA
	if _noche.sonando > 0.0:
		return TOCA_SONANDO
	return TOCA_CARGAR

## Lo de la prueba; si no se puede grabar, el cartel lo dice con las palabras de
## la noche, y ESC vuelve a la portada.
func _empezar_tramo() -> void:
	super._empezar_tramo()
	# Con libro, las misiones de esta noche y el reparto de las mejoras. Sin él, ningún renglón.
	if _estado == Estado.JUGANDO:
		for r: Array in _reglas.renglones_ini():
			_apunta(str(r[0]), r[1], r[2], r[3])
		# La campana que empieza medio llena, también en la mesa (es la que mira la sala).
		if _reglas.despiertos.has("campana"):
			_reflejar_campana()
	if _estado == Estado.FIN and not _grab.abierta():
		_vista.mostrar_cartel("NO SE PUEDE GUARDAR", PackedStringArray([
			"No se puede escribir en esta carpeta:",
			_dir_registro,
			"Sin guardar lo que pasa, la noche no cuenta, así que no se juega. Mira que la carpeta exista y se pueda escribir en ella.",
		]), [["ESC", "VOLVER A LA PORTADA"]], "")

## Deja la sesión: cierra el fichero y vuelve a la portada (con `[fin] cuenta_mejoras` y
## dejando la noche desde la pausa, al cartel corto; de ahí se vuelve a pasar por aquí).
func _cerrar_sesion() -> void:
	_grab.cerrar()
	_vista.ocultar_cinta()
	_vista.ocultar_noche()
	if _automatico:
		_siguiente_auto()
	elif _dejando:
		_dejando = false
		_mostrar_dejada()
	else:
		_ir_a_quien()

func _siguiente_auto() -> void:
	if _auto_sin_registro:
		# Sin `--registro=` no se juega sola: se queda en la portada, con manos.
		_auto.clear()
		_automatico = false
		_persona = ""
		_ir_a_quien()
		return
	if not _hay_numeros() and not _auto.is_empty():
		print("UNA NOCHE: no se juega sin manos, el fichero de números tiene un error: %s" % _error_cfg)
		_auto.clear()
	super._siguiente_auto()

# ------------------------------------------------------------------- teclas

func _unhandled_key_input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	var k := tecla.physical_keycode
	match _estado:
		Estado.QUIEN:
			var quien := ""
			match k:
				KEY_D:
					quien = _nombres[0]
				KEY_F:
					quien = _nombres[1]
				KEY_O:
					quien = "INVITADO"
				KEY_ENTER, KEY_KP_ENTER:
					quien = _ultima_persona()
				KEY_ESCAPE, KEY_SPACE:
					return
				_:
					_teclas_de_mirar(evento, k)
					return
			# Se relee SIEMPRE el fichero antes de empezar: se ha podido tocar con la
			# portada ya pintada. Sin números buenos no se juega (si ya está arreglado,
			# sí; si no, el cartel lo sigue diciendo). Con un error que la portada no
			# enseña, se repinta para que lo enseñe y no se empieza: quien juega
			# creería que prueba el número nuevo. Si ya lo enseñaba, se empieza con
			# los últimos buenos, a sabiendas.
			#
			# Pero antes, si la portada está esperando, la tecla se traga mientras dura
			# su espera (`_tecla_tragada`). Espera si acaba de retener (con D D
			# seguidas, la segunda no empieza la noche con el error un fotograma en
			# pantalla), si al llegar enseñó un error sin leer (con ESC y D seguidas
			# desde un cartel de fin que no lo enseñaba, tampoco) o si se llevó la
			# espera a medias del cartel de fin que retuvo (`_ir_a_quien`).
			#
			# Y si la portada acaba de salir (`[ayuda] espera_portada`), también se traga.
			# `_tecla_tragada` va PRIMERO y siempre: así una tecla tragada por la espera al
			# llegar reabre también la del aviso, si corre.
			var por_aviso := _tecla_tragada()
			if por_aviso or _portada_recien_llegada():
				return
			_releer()
			if not _hay_numeros():
				# Sin números buenos no se puede empezar: no hay nada que esperar.
				_mostrar_portada()
				return
			if _error_por_decir():
				if _error_misiones != "":
					# Como al llegar a la portada con las misiones ya mal: sin libro y sin velas.
					_aplicar_numeros()
					_abrir_libro(_ultima_persona())
					_reglas.dormir()
				_mostrar_portada()
				_abrir_espera()
				return
			_persona = quien
			_ir_a_que()
		Estado.FIN:
			if _fin_corre:
				return
			# ENTER en el cartel de fin que acaba de retener, dentro de su espera: nada.
			# ESC y las teclas de mirar siguen su camino.
			if (k == KEY_ENTER or k == KEY_KP_ENTER) and _tecla_tragada():
				return
			super._unhandled_key_input(evento)
		Estado.JUGANDO:
			if k == KEY_B:
				return
			super._unhandled_key_input(evento)
		_:
			super._unhandled_key_input(evento)

## Las teclas de mirar, menos dos: la X (la criatura que sigue la cámara) no hace
## nada, y la C se salta la vista CRIATURA, que aquí no tiene criatura que mirar.
func _teclas_de_mirar(evento: InputEvent, k: Key) -> void:
	if k == KEY_X:
		return
	super._teclas_de_mirar(evento, k)
	if k == KEY_C and not _camara_grande.fija and VISTAS[vista] == "CRIATURA":
		_camara_grande.tecla_camara(self)

## Al perder el foco, la pausa (con manos). El «cierre» lo apunta la prueba en su
## propio `_notification`, que Godot llama por su cuenta: aquí no se le llama.
func _notification(que: int) -> void:
	if que == NOTIFICATION_APPLICATION_FOCUS_OUT or que == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if _jugando() and not _automatico and not _sin_pausa_foco:
			_pausar()

# ---------------------------------------------------------------- utilidades

## 400.4 → «6:40», redondeando como la hoja de resultados.
func _duracion(segundos: float) -> String:
	var s := maxi(int(round(segundos)), 0)
	return "%d:%02d" % [s / 60, s % 60]

## «1 hora», «2 horas».
func _horas_texto(h: int) -> String:
	return "1 hora" if h == 1 else "%d horas" % h

## «NINGUNA HORA», «1 HORA», «2 HORAS».
func _horas_rotulo(h: int) -> String:
	return "NINGUNA HORA" if h <= 0 else _horas_texto(h).to_upper()

## 4 → «cuarta».
func _ordinal(n: int) -> String:
	return ORDINALES[n - 1] if n >= 1 and n <= ORDINALES.size() else "%dª" % n

