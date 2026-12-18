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
##
##     Godot --path <repo> res://cripta3d/una_noche/una_noche.tscn
##     (o `cripta3d/una_noche/JUGAR_UNA_NOCHE.bat`)
##
## TECLAS
##   en la portada   D · F · O eligen quién juega; ENTER, la última persona
##   jugando         A / D palas · ESPACIO (mantenido) lanza · P o ESC pausa
##   en la pausa     ENTER o P sigue · ESC deja la noche y vuelve a la portada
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
## `[pantalla] letrero_campana` y `segundos_vela`: el bloque «CAMPANA MAYOR» y los
## «+N s» / «−N s» de la vela.
var _letrero_campana := false
var _segundos_vela := false
var _vela_2d := false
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
	return ok

## El pie de la portada con un error del fichero de números: con la copia de
## `VER_EL_ALBA.bat`, lo que sí funciona; con cualquier otro fichero, el de siempre.
func _pie_error() -> String:
	return PIE_ERROR_COPIA if _ruta_numeros.replace("\\", "/").get_file() == COPIA_DEL_ALBA else PIE_ERROR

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

## ¿Hay que enseñar el error del fichero antes de empezar la noche? Sí si lo hay y
## el cartel de delante no lo está enseñando (enseña otro, o ninguno). Sin manos,
## nunca: una noche automática no puede quedarse esperando una tecla.
func _error_por_decir() -> bool:
	return not _automatico and _error_cfg != "" and _error_cfg != _error_dicho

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
	if _automatico or _fin_espera <= 0.0 or not _hay_numeros() or _error_cfg == "":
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

## Los párrafos `p` con el del error detrás, si hay error. Una copia: los de la
## noche se guardan aparte sin tocar.
func _con_error(p: PackedStringArray, error: String) -> PackedStringArray:
	var salida := p.duplicate()
	if error != "":
		salida.append(ERROR_CON_BUENOS % error)
	return salida

## Pasa los últimos números buenos a las reglas, a la sala, al sonido y a la
## escena. Sin números buenos no hace nada.
func _aplicar_numeros() -> void:
	if not _hay_numeros():
		return
	_reglas.aplicar(_num)
	_conectar_mejoras()
	_k = float(_num.dame("horas", "subida", _k))
	_baja = float(_num.dame("vela", "baja", _baja))
	_fin_apagado = float(_num.dame("fin", "apagado", _fin_apagado))
	_fin_espera = float(_num.dame("fin", "espera", _fin_espera))
	_pistas_noches = int(_num.dame("ayuda", "pistas_noches", _pistas_noches))
	_pistas_campana = bool(_num.dame("ayuda", "pistas_campana", _pistas_campana))
	_vela_2d = bool(_num.dame("ayuda", "vela_2d", _vela_2d))
	_espera_portada = float(_num.dame("ayuda", "espera_portada", _espera_portada))
	_mejores_de_ahora = bool(_num.dame("ayuda", "mejores_de_ahora", _mejores_de_ahora))
	_letrero_campana = bool(_num.dame("pantalla", "letrero_campana", _letrero_campana))
	_segundos_vela = bool(_num.dame("pantalla", "segundos_vela", _segundos_vela))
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
			_pista(PISTA_BOLA))
	_noche.derramado.connect(func(perdido: float) -> void:
		if _es_noche() and perdido > 0.0 and _mundo_n != null:
			_mundo_n.derrame()
		# Con `[sonido] cripta`, el derrame en su talla (sin él, `derrame` no hace nada).
		if _es_noche() and perdido > 0.0 and _son != null:
			_son.derrame(perdido))
	_noche.hora_cumplida.connect(_al_cumplir)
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
		if armada and not _armada_antes:
			# El sonido de armarse lo pide la escena de siempre («atrasar», que el
			# sonido de la noche convierte en la esquila).
			_pista(PISTA_ARMADA)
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
## aunque `aplicar` se llame en cada noche (reutiliza la misma `mejoras`).
func _conectar_mejoras() -> void:
	var m = _reglas.mejoras
	if m == null:
		return
	if not m.oferta_abierta.is_connected(_al_abrir_oferta):
		m.oferta_abierta.connect(_al_abrir_oferta)
	if not m.mejora_cogida.is_connected(_al_coger_mejora):
		m.mejora_cogida.connect(_al_coger_mejora)

func _al_abrir_oferta(numero: int) -> void:
	var m = _reglas.mejoras
	if m == null:
		return
	_apunta("n_oferta", numero, "+".join(PackedStringArray(m.encendidos.keys())),
		"+".join(PackedStringArray(m.encendidos.values())))

func _al_coger_mejora(mejora: String, sitio: String) -> void:
	var m = _reglas.mejoras
	_apunta("n_mejora", mejora, sitio, m.ofertas_hechas if m != null else 0)

func _golpe(tipo: String, dato: Variant, donde: Vector2 = Vector2.INF) -> void:
	_reglas.pieza = ReglasNoche.clave_de(tipo, dato, donde)
	_reglas.banco_golpe = ReglasNoche.banco_de(tipo, dato)
	var sumado := _reglas.repique_sumado
	super._golpe(tipo, dato, donde)
	_reglas.pieza = ""
	_reglas.banco_golpe = -1
	# Con `[sonido] cripta`, un golpe que suma lleva encima los granos del repique que
	# se lleva (sin él, `repique` no hace nada).
	if _es_noche() and _son != null and _reglas.repique_sumado > sumado:
		_son.repique(_reglas.repique)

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
	# Los destellos de la vela, siempre en el mismo sitio, encima del candelero.
	_vista.destellos_vela = _sitio_destellos()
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
			_vista.mostrar_cartel(_fin_titulo, _fin_parrafos,
				[["ENTER", "OTRA NOCHE"], ["ESC", "PORTADA"]], "")
			# Lo que este cartel dice del fichero: si el error ya va en su párrafo y el
			# fichero sigue igual, ENTER empieza a la primera; si no lleva ninguno, un
			# error nuevo retiene.
			_error_dicho = _fin_error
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
	if llama.x < 0.0 or not caja.has_area():
		return Vector2(-1.0, -1.0)
	# Lo que baja de la línea base la letra de los destellos, más su halo.
	var cuerpo := PantallaPrueba.GRA
	var bajo := 10.0
	if _vista._letra_cifra != null:
		bajo = _vista._letra_cifra.get_descent(cuerpo)
	bajo += float(maxi(int(cuerpo * 0.25), 2)) * 0.5
	return Vector2(llama.x * _vista.size.x + DESTELLOS_SOBRE_LA_CAJA.x,
		caja.position.y * _vista.size.y - bajo - DESTELLOS_SOBRE_LA_CAJA.y)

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
	# Sin `[ayuda] pistas_campana` solo salen la de lanzar y el aviso del alba.
	if not _pistas_campana and texto != PISTA_LANZAR and texto != AVISO_ALBA:
		return
	_pistas_dadas[texto] = true
	_pistas_cola.append(texto)

## Fuera la pista que haya en pantalla y las que esperaban turno.
func _quitar_pistas() -> void:
	_pistas_cola.clear()
	if marcador != null and marcador._aviso_texto != "":
		marcador.avisar("", ORO)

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
	_carga_antes = 0.0
	_armada_antes = false
	_fondo_jugando_solo()
	if _son != null:
		# Lo que estuviera sonando (una hora a medio dar, la vela) se corta: la
		# portada es callada.
		_son.mudo = true
		_son.callar_todo()
	_quitar_pistas()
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
	# El error se dice UNA vez, en su párrafo; el pie dice qué hacer.
	var pie := ""
	if not _hay_numeros():
		parrafos.append("No se puede jugar: el fichero de números tiene un error. %s" % _error_cfg)
		pie = _pie_error()
	else:
		parrafos.append(INSTRUCCIONES)
		if _error_cfg != "":
			parrafos.append(ERROR_CON_BUENOS % _error_cfg)
			pie = _pie_error()
	_vista.mostrar_cartel("UNA NOCHE", parrafos, [["D", _nombres[0]], ["F", _nombres[1]],
		["O", "INVITADO (OTRA PERSONA)"], ["ENTER", "JUGAR COMO %s" % _ultima_persona()]], pie)
	# En sus dos formas (sin números buenos o con ellos), la portada enseña el error
	# que haya: desde aquí, quien juega lo tiene delante.
	_error_dicho = _error_cfg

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
	_quitar_pistas()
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
	super._acabar_tramo(motivo)
	# LAS MEJORAS: acabe como acabe la noche (vela, alba, dejada, tiempo), no queda
	# ningún sitio encendido ni oferta en cola. Sin mejoras no hace nada.
	if _reglas.mejoras != null:
		_reglas.mejoras.cerrar()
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

## Los textos del cartel de fin, con la noche ya acabada. Y la noche, a los récords.
func _preparar_fin() -> void:
	var h := _noche.horas_cumplidas
	var segundos := _noche.reloj
	_fin_titulo = "VISTE EL ALBA" if _noche.alba else "LA VELA SE APAGA"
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
	# El error, si lo hay, en su párrafo del final; los de la noche se guardan sin él.
	_fin_parrafos_noche = p
	_fin_error = _error_cfg
	_fin_parrafos = _con_error(p, _fin_error)

## Las ánimas que faltaban para la hora siguiente, contadas como se ven.
func _animas_que_faltan() -> int:
	var parte := _noche.animas / maxf(_noche.animas_por_hora, 0.001)
	return clampi(int(ceil(float(ANIMAS) * (1.0 - parte) - 1.0e-6)), 1, ANIMAS)

## ENTER en un cartel. En el de fin: otra noche en el mismo fichero o, si los
## números han cambiado, en uno nuevo (la cabecera de un fichero vale para todo él).
##
## Si el fichero de números tiene un error que el cartel de fin no enseña, la noche
## no empieza: el cartel lo enseña (`_fin_con_error`) y espera otra ENTER, que solo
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
	_fin_parrafos = _con_error(_fin_parrafos_noche, _fin_error)
	_fin_corre = false
	_fin_cartel = true
	_vista.mostrar_cartel(_fin_titulo, _fin_parrafos,
		[["ENTER", "OTRA NOCHE"], ["ESC", "PORTADA"]], PIE_ERROR_FIN)
	_error_dicho = _fin_error

## LA PAUSA, con lo que pasa si se deja la noche dicho debajo.
func _pausar() -> void:
	super._pausar()
	if _estado != Estado.PAUSA:
		return
	_vista.mostrar_cartel("EN PAUSA", PackedStringArray(["La vela y la mesa están paradas."]),
		[["ENTER", "SEGUIR"], ["ESC", "DEJAR LA NOCHE — Si la dejas, vuelves a la portada y esta noche no cuenta para tu mejor noche."]], "")

## Lo de la prueba; si no se puede grabar, el cartel lo dice con las palabras de
## la noche, y ESC vuelve a la portada.
func _empezar_tramo() -> void:
	super._empezar_tramo()
	if _estado == Estado.FIN and not _grab.abierta():
		_vista.mostrar_cartel("NO SE PUEDE GUARDAR", PackedStringArray([
			"No se puede escribir en esta carpeta:",
			_dir_registro,
			"Sin guardar lo que pasa, la noche no cuenta, así que no se juega. Mira que la carpeta exista y se pueda escribir en ella.",
		]), [["ESC", "VOLVER A LA PORTADA"]], "")

## Deja la sesión: cierra el fichero y vuelve a la portada.
func _cerrar_sesion() -> void:
	_grab.cerrar()
	_vista.ocultar_cinta()
	_vista.ocultar_noche()
	if _automatico:
		_siguiente_auto()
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

