extends SceneTree

## SONDA DE LA ESCENA «UNA NOCHE»: la escena entera, sin manos, con ventana y a
## 60 fotogramas fijos. Las teclas se le mandan como las mandaría el teclado (con
## su tecla física) y los raíles se fuerzan llamando a la escena como la llama la
## mesa (`_al_entrar`, `_al_salir`, `_al_fallar`).
##
##     python cripta3d/herramientas/godot3d.py crudo --tiempo 900 --lineas 0 -- \
##         --path C:/dev/tilt-os-3d --windowed --fixed-fps 60 \
##         --script res://cripta3d/una_noche/sonda_una_noche.gd -- \
##         --numeros=C:/dev/cascabel-rumbo/una_noche/sonda/numeros_sonda.cfg \
##         --registro=C:/dev/cascabel-rumbo/una_noche/sonda/grab --sin-pausa-foco
##
## La escena lee sus opciones de la línea de órdenes, así que la sonda se lanza UNA
## vez y va REESCRIBIENDO su fichero de números (el de `--numeros=`) entre noches:
## la escena lo relee al elegir quién juega y al empezar cada noche, que es justo
## lo que se comprueba. Graba solo dentro de C:/dev/cascabel-rumbo/una_noche/sonda/
## (si `--registro=` apunta a otro sitio, no juega) y deja las capturas en
## C:/dev/cascabel-rumbo/una_noche/capturas/escena/ (o en `--mis-capturas=`).
##
## Las comprobaciones llevan la letra de su apartado y, las del arreglo de la
## escena, el número de su punto entre paréntesis: (1) nada encima del candelero
## (ni del marcador ni de la pantalla de la prueba, y los destellos de la vela,
## medidos con la vela alta y con la vela baja), (2) la cámara al empezar, (3) el
## sonido que calla, (4) las pistas (y el aviso del alba, que no sale ya amanecido),
## (5) el pie de la campana en un raíl, (6) las frases del fin, (7) la pausa y «no se
## puede guardar», (8) la portada, (9) la ayuda y las teclas C y X, (10) sin manos y
## sin `--registro=`, (11) el .bat, (12) `vela_2d`: la cinta, el candelero oculto y
## de vuelta. Lo que se OYE se mira en los reproductores de verdad (`playing`), no
## solo en la lista `oidos`, que en silencio no crece.
##
## Y las del remate de la escena: (13) la pista de lanzar, que no sale mientras se
## carga (tampoco si esperaba turno en la cola), queda para la bola siguiente y,
## tras un toque corto de ESPACIO (la bola sube y vuelve al carril), sale a los 3 s
## de soltar, (14) la pista de ARMADA, que dice qué raíles no la tocan, (15) las
## vistas de la C sin sitio (RASANTE, CORO y PLAZA), con el panel plano en vez del
## candelero mientras se juega y en la pausa, y el candelero (apagado en el fin) en
## la portada y en el fin; se mira en cada fotograma dibujado de toda la sonda,
## justo antes de dibujarlo, (16) la cifra grande a cero al empezar
## otra noche y en la portada, (17) la vista de la C, que no pasa de una persona a
## otra y sí a otra noche, (18) el cartel de fin del INVITADO, (19) la luz de la sala
## y el candelero (con una noche de mentira: la luz por grados, el candelero
## apagado, su caja, la campanilla y las velitas) y (20) que lo que se vigila de
## «nunca pasa» se ha llegado a mirar, y la noche sin manos con tope.
##
## Y las del 11-dic, los interruptores nuevos: (a) la portada que sale de
## `portada.txt` (con un texto de la sonda en su propio fichero, para que no se ponga
## roja el día que se cambie la frase de verdad), (6) «la primera hora» del cartel de
## fin, (11) el acceso VER_EL_ALBA.bat y (22) cada interruptor de [ayuda], [pantalla]
## y [sala] con el valor de hoy (el de `numeros.cfg`) y con el contrario (el de
## `BASE`, que es la demo del 7-dic y lo que miran todos los bloques de arriba): que
## llega a la escena y que hace lo que dice.
##
## Y (21) EL AVISO DEL FICHERO ESTROPEADO: si el fichero de números se deja mal
## escrito con el juego abierto, la primera ENTER del cartel de fin (o la primera
## D, F, O o ENTER de la portada) no empieza la noche, sino que enseña el error. El
## cartel que lo acaba de enseñar no hace caso a las teclas de empezar hasta que
## pasan `[fin] espera` segundos sin pulsar ninguna (cada una que llega antes se
## traga y vuelve a abrir la espera entera: quien aporrea ENTER no se salta el
## aviso); la primera pulsación de después, con el error ya leído, empieza con los
## números de antes. ESC y las teclas de mirar no esperan. Sin manos, nada de eso
## retiene ni espera.
##
## Y la PORTADA QUE AVISA AL LLEGAR TAMBIÉN ESPERA. El cartel de fin no relee el
## fichero: si se estropeó durante la noche, sale sin el error, y ESC seguido de la
## tecla de quien juega (el gesto de cambiar de persona) empezaba la noche con el
## error un fotograma en pantalla. Ahora la portada a la que se llega (con ESC desde
## el fin, al dejar la noche desde la pausa) con un error que el último cartel no
## enseñaba abre la espera entera, igual que si acabara de retener; y si se llega con
## ESC desde un cartel de fin que retuvo y cuya espera no había pasado, la espera
## sigue corriendo en la portada con lo que llevaba (ESC no la reabre). Un error que
## ya ha estado a la vista su espera entera sin teclas de empezar está LEÍDO: la
## portada a la que se llega con él empieza a la primera. Con `[fin] espera` a 0 no
## hay espera en ningún sitio. Y un error leído lo está solo mientras el fichero siga
## mal: si el juego lo lee bien una vez y la misma errata vuelve, es nueva y vuelve a
## hacer esperar ((k1), (k2) y, con el juego abierto con el fichero mal, (k3)).
##
## Y las dos opciones de la portada del 17-dic, apagadas en `BASE`: (26) `[ayuda]
## espera_portada` (la portada no hace caso a D, F, O ni ENTER hasta que lleva esos
## segundos a la vista; al llegar con `_ir_a_quien`, al acabar la noche y al dejarla;
## ESC, P y C siguen como siempre; y con el aviso de un error, manda la más larga, sin
## pisarse) y (27) `[ayuda] mejores_de_ahora` (con grabaciones fabricadas en su carpeta:
## solo las noches con la huella de ahora, encendida o apagada; la ENTER y las pistas,
## de todas).
##
## Lo nuevo de la escena se llama con `get`, `set` y `call`: así la sonda también
## compila contra la escena de antes del arreglo, y sus fallos se pueden ver.
##
## Imprime una línea por fallo («FALLO: …»), los datos medidos («DATO: …») y al
## final «sonda_una_noche: N comprobaciones, F fallos».

const UnaNoche := preload("res://cripta3d/una_noche/una_noche.gd")
const ReglasNoche := preload("res://cripta3d/una_noche/reglas_noche.gd")
const SonidoNoche := preload("res://cripta3d/una_noche/sonido_noche.gd")
const Prueba := preload("res://cripta3d/prueba/prueba.gd")
const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const Marcador := preload("res://cripta3d/marcador.gd")
const Noche := preload("res://cripta3d/prueba/noche.gd")
const Numeros := preload("res://cripta3d/una_noche/numeros.gd")
const Telemetria := preload("res://cripta3d/prueba/telemetria.gd")
const ESCENA := "res://cripta3d/una_noche/una_noche.tscn"
const BAT := "res://cripta3d/una_noche/JUGAR_UNA_NOCHE.bat"
const SOLO_AQUI := "C:/dev/cascabel-rumbo/una_noche/sonda"
const CAPTURAS := "C:/dev/cascabel-rumbo/una_noche/capturas/escena"
const FPS := 60.0
const PROHIBIDOS_OIDO := ["combo", "salvaguarda", "reloj", "rampa_fuerte"]
const CAMPANADAS := ["campanada_chica", "campanada_mediana", "campanada_grande"]
const TITULOS_FIN := ["LA VELA SE APAGA", "VISTE EL ALBA"]
## Los textos del arreglo, escritos aquí: con las constantes de la escena, la sonda
## no compilaría contra la de antes.
const P_TOQUE := "EL TOQUE GASTA EL REPIQUE Y ALIMENTA LA VELA"
const P_ANIMA := "CADA LLAMA AZUL ES UN ÁNIMA · CON SEIS SE CUMPLE UNA HORA"
const P_LANZAR := "MANTÉN ESPACIO PARA LANZAR LA BOLA"
const P_ALBA := "SI CUMPLES LA PRÓXIMA HORA, AMANECE"
const PIE_ERROR := "Corrige el fichero de números y vuelve a elegir quién juega."
## (8) El pie con la copia de VER_EL_ALBA.bat, escrito a mano (no leído del juego).
const PIE_ERROR_COPIA := "Corrige numeros.cfg, cierra el juego (Alt + F4) y vuelve a abrir el acceso."
## (11) La expresión con la que VER_EL_ALBA.bat cambia la línea de horas_alba, tal cual.
const EXPR_ALBA := "(?m)^[ \\t]*horas_alba[ \\t]*=[^\\r\\n]*"
## (11) El acceso para ver el alba (la copia de numeros.cfg con `horas_alba = 1`).
const BAT_ALBA := "res://cripta3d/una_noche/VER_EL_ALBA.bat"
const NUMEROS_REAL := "res://cripta3d/una_noche/numeros.cfg"
## (a) y (22) El texto de portada de la sonda, en SU fichero (dentro de `SOLO_AQUI`):
## con `horas_alba` = 3 de `BASE`, `{hora}` sale «tercera». Nada de lo de aquí es de
## `portada.txt`: la frase de verdad se puede cambiar sin que la sonda se entere.
const PORTADA_SONDA := "C:/dev/cascabel-rumbo/una_noche/sonda/portada_sonda.txt"
const PORTADA_NO_EXISTE := "C:/dev/cascabel-rumbo/una_noche/sonda/portada_que_no_existe.txt"
const P_SONDA_1 := "SONDA: mete la bola por los raíles."
const P_SONDA_2_BRUTO := "A la {hora} hora amanece, y {hora} es {hora}."
const P_SONDA_2 := "A la tercera hora amanece, y tercera es tercera."
## La frase de serie de la portada (la del encargo del 11-dic), con la hora que falte.
const PORTADA_SERIE := "Mete la bola por los raíles. Cada campanada da vela. A la %s hora, amanece."
## La explicación de debajo de «ESC · DEJAR LA NOCHE» (el cartel la parte por « — »).
const PAUSA_EXPLICA := "Si la dejas, vuelves a la portada y esta noche no cuenta para tu mejor noche."
## (14) La pista de ARMADA: la de siempre (la tocan todos) y las que dicen cuáles no
## (la de hoy sale de numeros.cfg: no la tocan la ESCALERA ni, desde el 11-dic, la ESCALINATA).
const P_ARMADA_TODOS := "ARMADA · EL PRÓXIMO RAÍL QUE COMPLETES LA TOCA"
const P_ARMADA_HOY := "ARMADA · COMPLETA UN RAÍL Y LA TOCAS · NO VALEN ESCALERA NI ESCALINATA"
## La de la escena de la sonda: sus números (`BASE`) solo dejan tocar a cinco raíles,
## así que ahí no la tocan ni el ALTAR ni la ESCALERA, diga lo que diga numeros.cfg.
const P_ARMADA_ESCENA := "ARMADA · COMPLETA UN RAÍL Y LA TOCAS · NO VALEN ALTAR NI ESCALERA"
const P_ARMADA_UNO := "ARMADA · COMPLETA UN RAÍL Y LA TOCAS · NO VALE ALTAR"
const P_ARMADA_POCOS := "ARMADA · COMPLETA UN RAÍL Y LA TOCAS · NO TODOS VALEN"
## (15) Las vistas de la C en las que el candelero tapaba la mesa.
const VISTAS_PLANAS := ["RASANTE", "CORO", "PLAZA"]
## (18) El cartel de fin del INVITADO.
const INVITADO_NUEVA := "NUEVA MEJOR NOCHE DE UN INVITADO"
## (19) La luz de la sala, escrita aquí y no leída de `mundo_noche.gd`: por cuánto
## se multiplica la exposición de base, con `[vela] baja` = 20.
const LUZ_ESPERADA := {"sin_encender": 0.60, "v60": 1.0, "v35": 0.856, "v25": 0.712,
	"v20": 0.64, "v5": 0.64, "alba_v60": 1.12, "alba_v10": 0.7168, "apagada": 0.36}
const BRILLO_APAGADO_ESPERADO := 0.4
const INCLINA_MAX_ESPERADA := 25.0
## (21) El pie del cartel de fin que se queda enseñando un error del fichero, y el
## párrafo de ese error (el de siempre, con el error detrás).
const PIE_FIN_ERROR := "Corrige el fichero de números y pulsa ENTER."
const ERROR_BUENOS := "El fichero de números tiene un error y se juega con los últimos buenos: %s"
const SE_JUEGA_CON_BUENOS := "se juega con los últimos buenos"

## Los números de la sonda (cfg A). Ánimas y precios pequeños, piezas a cero (los
## golpes de verdad no suman: el repique solo sale de los raíles que se fuerzan),
## vela que no se enciende sola, alba en la tercera hora.
const BASE := [
	["vela", "inicial", "150.0"], ["vela", "tope", "200.0"], ["vela", "por_drenaje", "3.0"],
	["vela", "encendido_solo", "600.0"], ["vela", "regalo_hora", "4.0"], ["vela", "baja", "5.0"],
	["horas", "precio_hora_1", "10.0"], ["horas", "animas_por_hora", "12.0"],
	["horas", "subida", "1.0"], ["horas", "horas_alba", "3"], ["horas", "alba_termina", "false"],
	["campana", "carga_entradas", "1.0"], ["campana", "sonando", "0.2"], ["campana", "derrame", "0.5"],
	["pagan", "orbita", "20"], ["pagan", "cometa", "100"], ["pagan", "estacion", "250"],
	["tocan", "orbita", "true"], ["tocan", "cometa", "true"], ["tocan", "estacion", "true"],
	["tocan", "gusano", "true"], ["tocan", "escalinata", "true"],
	["piezas", "bumper", "0"], ["piezas", "incensario", "0"], ["piezas", "sling", "0"],
	["piezas", "diana", "0"], ["piezas", "exvoto", "0"], ["piezas", "banco", "0"],
	["piezas", "banco_exvotos", "0"], ["piezas", "torno", "0"], ["piezas", "torno_abside", "0"],
	["piezas", "sarcofago", "0"], ["piezas", "relicario", "0"], ["piezas", "relicario_aparte", "true"],
	["sonido", "toque_mediano_s", "8.0"], ["sonido", "toque_grande_s", "20.0"],
	["sonido", "campanas_db", "0.0"], ["sonido", "esquila_db", "0.0"], ["sonido", "vela_db", "0.0"],
	# El sonido de cripta del 11-dic, APAGADO (cripta = false): el sonido del 7-dic. Los
	# demás, a su valor de numeros.cfg (sin cripta no hacen nada). Lo prueba el bloque (23).
	["sonido", "cripta", "false"], ["sonido", "llamada_cada_s", "8.0"], ["sonido", "llamada_db", "-6.0"],
	["sonido", "llamada_arriba", "true"], ["sonido", "latido_en_saque", "true"],
	["sonido", "ensena_db", "0.0"], ["sonido", "agache_db", "-8.0"],
	# Y la mesa de cripta (paso 4), APAGADA: los golpes de la mesa del 7-dic.
	["sonido", "mesa_cripta", "false"], ["sonido", "braseros_afinados", "false"],
	["sonido", "mesa_db", "0.0"], ["sonido", "pala_db", "0.0"], ["sonido", "sala_db", "0.0"],
	["sonido", "tope_rafaga", "3"],
	# Las cinco opciones del sonido (17-dic), apagadas: como el 7-dic, que es también lo de
	# serie. El bloque (24) las enciende y mira que llegan al sonido.
	["sonido", "agache_hora", "false"], ["sonido", "aire_calla_al_final", "false"],
	["sonido", "primera_bola_suena", "false"], ["sonido", "dianas_sueltas", "false"],
	["sonido", "campanada_por_valor", "false"],
	["fin", "apagado", "1.0"], ["fin", "espera", "0.5"],
	["ayuda", "pistas_noches", "3"], ["ayuda", "pistas_campana", "true"], ["ayuda", "vela_2d", "false"],
	# Las dos de la portada (17-dic), apagadas: como el 7-dic, que es también lo de serie.
	# Las prueban los bloques (26) y (27).
	["ayuda", "espera_portada", "0.0"], ["ayuda", "mejores_de_ahora", "false"],
	# Los interruptores del 11-dic, AL REVÉS de numeros.cfg: la demo del 7-dic, que es lo
	# que miran todos los bloques de esta sonda. El bloque (22) prueba los de hoy.
	["pantalla", "letrero_campana", "true"], ["pantalla", "segundos_vela", "true"],
	["sala", "disco", "false"], ["sala", "bocas_arden", "false"], ["sala", "campanilla", "true"],
	# La campana grande y el rótulo (12-dic): como el 7-dic, que es también lo de serie.
	["sala", "campana_grande", "2"], ["sala", "rotulo_campana", "false"],
	# Las mejoras (18-dic), APAGADAS: como el 7-dic, que es también lo de serie. Los demás
	# números, a su valor de numeros.cfg (apagadas no hacen nada).
	["mejoras", "encendidas", "false"], ["mejoras", "braseros", "true"], ["mejoras", "lapidas", "true"],
	["mejoras", "vela", "true"], ["mejoras", "mas_brasero", "100"], ["mejoras", "tope_brasero", "1000"],
	["mejoras", "paso_lapida", "1.0"], ["mejoras", "fila_doble", "2.0"], ["mejoras", "vela_fila", "12.0"],
]

var inst: UnaNoche = null
## (23) Lo de cripta que se ha oído con `[sonido] cripta` en false (no debe haber nada).
var _cripta_sin_cripta := {}
## (24) La mesa de cripta: lo nuevo que sonó sin `cripta` y `mesa_cripta`; lo del 2D que
## sonó con ellos; y los fotogramas con un bucle de la sala sonando donde no toca (en la
## portada, o sin la mesa de cripta).
var _mesa_sin_mesa := {}
var _mesa_2d_con_mesa := {}
var _bucle_fuera := 0
var _bucle_fuera_ej := ""
## (23) Fotogramas en que la cuenta de la llamada corría con la campana SIN armar (en este
## fotograma y en el de antes: un toque de la mesa a mitad de fotograma no cuenta).
var _llamada_sin_lista := 0
var _vig_armada := false
var _ruta_cfg := ""
var _registro := ""
var _capturas := CAPTURAS
## PARA VER QUE FALLA cuando debe (17-dic): `--sustituir=C:/copia_rota.gd`, un guion que
## hereda de `una_noche.gd` (`extends "res://cripta3d/una_noche/una_noche.gd"`) y estropea
## alguna de sus funciones. La sonda juega con él en vez de con la escena: así se ve fallar
## sin tocar los ficheros del repo. Vacío, la escena de siempre.
## Si lleva un «=» (el formato de las otras sondas) o la copia no existe, para en rojo con
## «no sé qué sustituir». Con esta opción la escena se monta desde el guion (`.new()`), no
## desde el fichero de escena.
var _sustituto := ""
var _n := 0
var _fallos := 0
var _cuadro_n := 0
var _idx: Dictionary = {}

# --- lo que se vigila en cada fotograma
var _oidos_todos: Dictionary = {}
var _sonados_todos: Dictionary = {}
var _avisos: Array[String] = []
var _aviso_t_antes := 999.0
var _aviso_texto_antes := ""
var _caza_vista := false
var _pie_mal := ""
var _pies_vistos: Dictionary = {}
var _pies_anchos: Dictionary = {}
var _fin_fuera_de_fin := 0
var _armada_mentira := 0
## Veces que sale el aviso del alba con el alba ya hecho.
var _alba_mentira := 0
## Fotogramas con algo del marcador encima de la caja del candelero, y el primero.
var _tapan := 0
var _tapan_jugando := 0
var _tapa_ej := ""
## Lo mismo con lo que pinta la pantalla de la prueba (el panel plano de la vela,
## la cinta, los destellos).
var _tapan_vista := 0
var _tapa_vista_ej := ""
var _caja_vista := false
## La pista más larga en pantalla: 0 sin ver, 1 por capturar, 2 capturada.
var _pista_larga := 0
## (20) Lo que se ha llegado a mirar: fotogramas con marcador, pies medidos contra
## su bloque, pistas de ARMADA vistas (y cuántas no decían lo que tocaba), y
## fotogramas con el cartel de fin en el fin.
var _marcador_mirado := 0
var _pies_medidos := 0
var _armadas_vistas := 0
var _armada_otra := ""
var _fin_mirado := 0
## (15) La vela en cada fotograma DIBUJADO (se mira justo antes de dibujar, con lo
## de la escena ya hecho): sin `vela_2d`, jugando o en la pausa en una vista sin
## sitio, el panel plano y no el candelero; en todo lo demás (la portada, el fin),
## el candelero y no el panel; con `vela_2d`, nunca el candelero. Fotogramas
## mirados, los que no cumplen (por «vista/estado») y el primero de ellos.
var _vela_mirados := 0
var _vela_mal := 0
var _vela_mal_por: Dictionary = {}
var _vela_mal_ej := ""
## Fotogramas mirados en una vista sin sitio, por «vista/estado».
var _vela_casos: Dictionary = {}
## Mientras `_trazar`, cada fotograma dibujado: [estado, vista, panel, candelero,
## caja del candelero].
var _trazar := false
var _traza: Array = []
## (22) Mientras `_mirar_destellos`, los textos de los destellos que había en la pantalla
## de la prueba justo antes de dibujar: lo que se ve de verdad, no lo que nace entre dos
## fotogramas y se quita antes de dibujarse.
var _mirar_destellos := false
var _destellos_dibujados: Dictionary = {}

func _initialize() -> void:
	_correr()

# ------------------------------------------------------------------ utilidades

func _ok(cond: bool, que: String) -> void:
	_n += 1
	if not cond:
		_fallos += 1
		print("FALLO: " + que)

func _dato(texto: String) -> void:
	print("DATO: " + texto)

func _tecla(k: Key, pulsada: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = k
	ev.keycode = k
	ev.pressed = pulsada
	Input.parse_input_event(ev)

func _cuadro() -> void:
	await process_frame
	_cuadro_n += 1
	_vigilar()
	if _pista_larga == 1:
		_pista_larga = 2
		await _capturar("pista_larga")

func _cuadros(n: int) -> void:
	for _i in n:
		await _cuadro()

func _segundos(s: float) -> void:
	await _cuadros(int(ceil(s * FPS)))

## Pulsa y suelta en el fotograma siguiente.
func _pulsar(k: Key) -> void:
	_tecla(k, true)
	await _cuadro()
	_tecla(k, false)

## Lo que suena DE VERDAD ahora mismo en el sonido de la escena: los nombres de
## los reproductores que están sonando y no están en pausa.
func _suenan() -> PackedStringArray:
	var salida := PackedStringArray()
	if inst == null or not is_instance_valid(inst) or inst._son == null:
		return salida
	for hijo in inst._son.get_children():
		var v := hijo as AudioStreamPlayer
		if v != null and v.playing and not v.stream_paused and v.stream != null:
			salida.append(v.stream.resource_path.get_file().get_basename())
	return salida

## La caja del candelero, en el lienzo del marcador. Vacía sin candelero.
func _caja_candelero() -> Rect2:
	if inst == null or not is_instance_valid(inst) or inst._mundo_n == null or inst.marcador == null:
		return Rect2()
	var c: Rect2 = inst._mundo_n.candelero_en_pantalla()
	var s: Vector2 = inst.marcador.size
	return Rect2(c.position * s, c.size * s)

## La punta de la llama, en el lienzo de la pantalla de la prueba.
func _llama() -> Vector2:
	var l: Vector2 = inst._mundo_n.llama_en_pantalla()
	if l.x < 0.0:
		return l
	return l * inst._vista.size

## ¿Se ve algo del candelero? (Alguno de sus nodos, visible en el árbol.)
func _candelero_se_ve() -> bool:
	var cand: Object = inst._mundo_n._candelero
	if cand == null:
		return false
	for gi: Variant in cand.get("_mios"):
		if is_instance_valid(gi) and (gi as Node3D).is_visible_in_tree():
			return true
	return false

## Los rectángulos del texto de los destellos de la vela («+N s», «−N s») en el
## lienzo de la pantalla de la prueba, como los pinta `_dibujar_destellos` (que los
## apila y los hace subir), con la altura entera de la letra (subida y bajada) y
## su halo.
func _rects_destellos() -> Array[Rect2]:
	var v := inst._vista
	var lienzo: Vector2 = v.size
	var w: float = v._ancho_esquina(lienzo)
	var izq := Vector2(v.MARGEN + w * 0.5, lienzo.y - 214.0)
	var dv: Vector2 = v.destellos_vela
	var pila := 0
	var salida: Array[Rect2] = []
	for i in range(v._destellos.size() - 1, -1, -1):
		var dd: Dictionary = v._destellos[i]
		var texto: String = dd["texto"]
		if not (texto.begins_with("+") or texto.begins_with("−") or texto.begins_with("-")):
			continue
		var u: float = float(dd["t"]) / float(v.DESTELLO_DURA)
		var p := dv if dv.x >= 0.0 else izq
		p.y -= 20.0 * (1.0 - pow(1.0 - u, 2.0)) + 30.0 * float(pila)
		pila += 1
		var f: Font = v._letra_cifra
		var cuerpo: int = v.GRA
		var ancho: float = v._ancho(f, cuerpo, texto)
		if ancho > w * 1.25:
			cuerpo = v.TITULO
			ancho = v._ancho(f, cuerpo, texto)
		if dv.x >= 0.0:
			p.x = dv.x + ancho * 0.5
		p.x = clampf(p.x, v.MARGEN + ancho * 0.5, lienzo.x - v.MARGEN - ancho * 0.5)
		var halo := float(maxi(int(cuerpo * 0.25), 2)) * 0.5
		salida.append(Rect2(p.x - ancho * 0.5, p.y - f.get_ascent(cuerpo), ancho,
			f.get_ascent(cuerpo) + f.get_descent(cuerpo)).grow(halo))
	return salida

## (1) Los destellos de la vela con el cirio a `parte` de su tope: un «+16 s» y,
## 0,2 s después, un «−3 s» (se apilan), mirados en cada fotograma de su vida contra
## la caja del candelero y contra el borde de arriba de la pantalla. Devuelve
## [punto de salida, fotogramas encima de la caja, fotogramas fuera, ejemplo].
func _destellos_contra_caja(parte: float) -> Array:
	var r := inst._reglas
	r.vela = parte * r.vela_tope
	await _segundos(1.0)
	var salida: Vector2 = inst._vista.destellos_vela
	inst._vista.destello("+16 s", Color.WHITE)
	var encima := 0
	var fuera := 0
	var ej := ""
	for i in int(1.6 * FPS):
		if i == int(0.2 * FPS):
			inst._vista.destello("−3 s", Color.WHITE)
		await _cuadro()
		var caja := Rect2(inst._mundo_n.candelero_en_pantalla().position * inst._vista.size,
			inst._mundo_n.candelero_en_pantalla().size * inst._vista.size)
		for t in _rects_destellos():
			if caja.has_area() and t.intersects(caja):
				encima += 1
				if ej == "":
					ej = "texto %s, caja %s" % [str(t), str(caja)]
				break
		for t in _rects_destellos():
			if t.position.y < 0.0 or t.position.x < 0.0 or t.end.x > inst._vista.size.x:
				fuera += 1
				break
	return [salida, encima, fuera, ej]

func _vigilar() -> void:
	if inst == null or not is_instance_valid(inst):
		return
	if inst._son != null:
		for nombre in inst._son.oidos:
			_oidos_todos[nombre] = true
			# (23) Sin `[sonido] cripta`, nada de lo de cripta suena nunca.
			if not inst._son.cripta and nombre in SonidoNoche.CRIPTA:
				_cripta_sin_cripta[nombre] = true
			# (24) Sin las dos, nada de la mesa nueva; con las dos, nada de los golpes del 2D.
			var con_mesa: bool = inst._son.cripta and inst._son.mesa_cripta
			if not con_mesa and nombre in SonidoNoche.MESA_CRIPTA:
				_mesa_sin_mesa[nombre] = true
			if con_mesa and (nombre in SonidoNoche.CALLADOS_MESA or SonidoNoche.CAMBIOS_MESA.has(nombre)):
				_mesa_2d_con_mesa[nombre] = true
		# (24) Los bucles de la sala: solo con la mesa de cripta y fuera de la portada.
		for b in ["aire_sala_bucle", "llama_bucle"]:
			if inst._son.bucle_suena(b) and (inst._son.mudo or not (inst._son.cripta and inst._son.mesa_cripta)):
				_bucle_fuera += 1
				if _bucle_fuera_ej == "":
					_bucle_fuera_ej = "%s con mudo %s, cripta %s, mesa_cripta %s, estado %s" % [b, inst._son.mudo,
						inst._son.cripta, inst._son.mesa_cripta, inst._estado]
		# (23) La cuenta de la llamada solo corre con la campana lista: con ella sin armar
		# tiene que estar a cero (lo pide la escena cada fotograma con `_noche.armada`).
		if inst._son.cripta and inst._noche != null:
			var arm: bool = inst._noche.armada
			if inst._son._t_llamada > 0.0 and not arm and not _vig_armada:
				_llamada_sin_lista += 1
			_vig_armada = arm
	for nombre in _suenan():
		_sonados_todos[nombre] = true
	var m := inst.marcador
	if m != null:
		_marcador_mirado += 1
		if m._aviso_t < _aviso_t_antes or m._aviso_texto != _aviso_texto_antes:
			if m._aviso_texto != "":
				_avisos.append(m._aviso_texto)
				# (14) Todas las pistas de ARMADA empiezan así, digan lo que digan detrás.
				if m._aviso_texto.begins_with("ARMADA ·"):
					_armadas_vistas += 1
					if not inst._reglas.armada:
						_armada_mentira += 1
					var debe := _texto_armada()
					if m._aviso_texto != debe and _armada_otra == "":
						_armada_otra = "«%s» y tocaba «%s»" % [m._aviso_texto, debe]
				if m._aviso_texto == P_ALBA and inst._reglas.alba:
					_alba_mentira += 1
		_aviso_t_antes = m._aviso_t
		_aviso_texto_antes = m._aviso_texto
		if _pista_larga == 0 and m._aviso_texto == P_ANIMA and m._aviso_t > 0.6:
			_pista_larga = 1
		if not m._caza_lineas.is_empty() or m.con_caza:
			_caza_vista = true
		if m.pie_puntos != "REPIQUE":
			_pie_mal = m.pie_puntos
		var lim: float = m._ancho_esquina(m.size)
		for k: Variant in m.pies_campana:
			var t := str(m.pies_campana[k])
			_pies_vistos[t] = true
			if m._letra_rotulo != null:
				_pies_medidos += 1
				if m._ancho(m._letra_rotulo, Marcador.PEQ, t) > lim + 0.5:
					_pies_anchos[t] = "%.0f de %.0f" % [m._ancho(m._letra_rotulo, Marcador.PEQ, t), lim]
		# (1) Nada del marcador encima del candelero: ni el sello, ni las teclas, ni
		# las pistas, ni el pie de la campana. Se mira en sus penumbras, que van
		# detrás de todo lo que escribe.
		var caja := _caja_candelero()
		if caja.has_area():
			if not _caja_vista:
				_caja_vista = true
				_dato("(1) caja del candelero en el lienzo: %s" % str(caja))
			for v: Vector4 in m._cajas:
				if v.z > 0.5 and v.w > 0.5 and Rect2(v.x, v.y, v.z, v.w).intersects(caja):
					_tapan += 1
					if inst._estado == Prueba.Estado.JUGANDO:
						_tapan_jugando += 1
					if _tapa_ej == "":
						_tapa_ej = "%s (estado %d, fotograma %d)" % [str(Rect2(v.x, v.y, v.z, v.w)), inst._estado, _cuadro_n]
					break
			# Y lo que pinta la pantalla de la prueba: con `vela_2d = false`, nada (ni
			# los destellos); con `true`, el candelero no se ve y su caja es vacía.
			if inst._vista != null:
				for v: Vector4 in inst._vista._cajas:
					if v.z > 0.5 and v.w > 0.5 and Rect2(v.x, v.y, v.z, v.w).intersects(caja):
						_tapan_vista += 1
						if _tapa_vista_ej == "":
							_tapa_vista_ej = "%s (estado %d, fotograma %d, vela_2d %s)" % [
								str(Rect2(v.x, v.y, v.z, v.w)), inst._estado, _cuadro_n, str(inst._vela_2d)]
						break
	if inst._vista != null and inst._vista.hay_cartel() and inst._vista._titulo in TITULOS_FIN:
		if inst._estado != Prueba.Estado.FIN:
			_fin_fuera_de_fin += 1
		else:
			_fin_mirado += 1

## (15) Lo que se va a dibujar en este fotograma, con la regla de la vela.
func _al_dibujar() -> void:
	if inst == null or not is_instance_valid(inst) or inst._cargando or inst._vista == null:
		return
	if _mirar_destellos:
		for dd: Dictionary in inst._vista._destellos:
			_destellos_dibujados[str(dd["texto"])] = true
	if inst._mundo_n == null or inst._mundo_n._candelero == null or inst._camara_grande == null:
		return
	var estado: int = inst._estado
	var nombre := _nombre_vista()
	var panel := _panel_plano()
	var cand := _candelero_se_ve()
	var en_juego := estado == Prueba.Estado.JUGANDO or estado == Prueba.Estado.PAUSA
	var plana := en_juego and nombre in VISTAS_PLANAS
	var bien := not cand
	if not inst._vela_2d:
		bien = panel == plana and cand != plana
	var clave := "%s/%s" % [nombre, str(Prueba.Estado.find_key(estado))]
	_vela_mirados += 1
	if nombre in VISTAS_PLANAS:
		_vela_casos[clave] = int(_vela_casos.get(clave, 0)) + 1
	if not bien:
		_vela_mal += 1
		_vela_mal_por[clave] = int(_vela_mal_por.get(clave, 0)) + 1
		if _vela_mal_ej == "":
			_vela_mal_ej = "%s, panel %s, candelero %s, vela_2d %s (fotograma %d)" % [clave, str(panel), str(cand),
				str(inst._vela_2d), _cuadro_n]
	if _trazar:
		_traza.append([estado, nombre, panel, cand, inst._mundo_n.candelero_en_pantalla().has_area()])

## (15) De la traza, los fotogramas dibujados en `estado`: [cuántos, con el panel,
## con el candelero, con su caja, vistas en que salen].
func _en_traza(estado: int) -> Array:
	var n := 0
	var con_panel := 0
	var con_cand := 0
	var con_caja := 0
	var vistas: Dictionary = {}
	for t: Array in _traza:
		if int(t[0]) != estado:
			continue
		n += 1
		con_panel += 1 if bool(t[2]) else 0
		con_cand += 1 if bool(t[3]) else 0
		con_caja += 1 if bool(t[4]) else 0
		vistas[t[1]] = true
	return [n, con_panel, con_cand, con_caja, ", ".join(PackedStringArray(vistas.keys()))]

## (15) La C hasta la vista `nombre` (como mucho ocho veces).
func _ir_a_vista(nombre: String) -> void:
	for _i in 8:
		if _nombre_vista() == nombre:
			return
		await _pulsar(KEY_C)
		await _cuadros(2)

## (15) Se apaga la vela en la vista que haya y se mira el fin fotograma a
## fotograma, desde el primero dibujado hasta que admite teclas. Devuelve lo de
## `_en_traza` del fin, más el brillo del candelero al final.
func _fin_en_vista() -> Array:
	_traza.clear()
	_trazar = true
	inst._reglas.apagar_ya()
	for _i in 300:
		await _cuadro()
		if inst._estado == Prueba.Estado.FIN and not inst._fin_corre and inst._vista.hay_cartel():
			break
	await _cuadros(3)
	_trazar = false
	var fin := _en_traza(Prueba.Estado.FIN)
	fin.append(float(inst._mundo_n._candelero.get("brillo")))
	return fin

## (15) ¿El fin `fin` (de `_fin_en_vista`) enseña el candelero apagado, con su
## caja, y no el panel, en todos sus fotogramas?
func _fin_con_candelero(fin: Array) -> bool:
	var n := int(fin[0])
	return n > 0 and int(fin[1]) == 0 and int(fin[2]) == n and int(fin[3]) == n \
		and inst._reglas.terminada and float(fin[5]) < 0.99

func _capturar(nombre: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var ruta := _capturas.path_join(nombre + ".png")
	img.save_png(ruta)
	_dato("captura %s (%dx%d)" % [ruta, img.get_width(), img.get_height()])

func _escribir_cfg(cambios: Dictionary = {}, sin: String = "") -> void:
	var lineas := PackedStringArray(["; Números de la SONDA de la escena (los escribe ella)."])
	var seccion := ""
	for t: Array in BASE:
		var s := str(t[0])
		var clave := "%s.%s" % [s, str(t[1])]
		if clave == sin:
			continue
		if s != seccion:
			seccion = s
			lineas.append("")
			lineas.append("[%s]" % s)
		lineas.append("%s = %s" % [str(t[1]), str(cambios.get(clave, t[2]))])
	var f := FileAccess.open(_ruta_cfg, FileAccess.WRITE)
	f.store_string("\n".join(lineas) + "\n")
	f.close()

func _csvs() -> PackedStringArray:
	var lista := PackedStringArray()
	var d := DirAccess.open(_registro)
	if d == null:
		return lista
	for f in d.get_files():
		if f.ends_with(".csv"):
			lista.append(_registro.path_join(f))
	lista.sort()
	return lista

func _jugando() -> bool:
	return inst._estado == Prueba.Estado.JUGANDO

func _en_carril() -> bool:
	var b := inst.mesa.bolas[0]
	return b.viva and b.en_carril

func _parrafos() -> PackedStringArray:
	return inst._vista._parrafos

func _hay_parrafo(texto: String) -> bool:
	for p in inst._vista._parrafos:
		if p.find(texto) >= 0:
			return true
	return false

## Cuántas veces sale `texto` en el cartel (párrafos y pie).
func _veces_en_cartel(texto: String) -> int:
	if texto == "":
		return 0
	var n := 0
	for p in inst._vista._parrafos:
		if p.find(texto) >= 0:
			n += 1
	if inst._vista._pie.find(texto) >= 0:
		n += 1
	return n

func _opcion(tecla: String) -> String:
	for o in inst._vista._opciones:
		if o.size() >= 2 and o[0] == tecla:
			return o[1]
	return ""

## Lo que va debajo de una opción (lo de detrás de « — »).
func _explica(tecla: String) -> String:
	for o in inst._vista._opciones:
		if o.size() >= 3 and o[0] == tecla:
			return o[2]
	return ""

func _nuevos(nombres: PackedStringArray, buscado: Array) -> bool:
	for n in nombres:
		if n in buscado:
			return true
	return false

func _tiene_tecla(lista: Array, tecla: String, que: String) -> bool:
	for par: Variant in lista:
		var a := par as Array
		if a != null and a.size() >= 2 and str(a[0]) == tecla and str(a[1]) == que:
			return true
	return false

func _pie(clave: String) -> String:
	return str(inst.marcador.pies_campana.get(clave, ""))

func _rot(rail: String) -> String:
	return inst._reglas_grande.rotulo(rail)

## ¿Está `texto` en pantalla ahora mismo como aviso del marcador?
func _aviso_en_pantalla(texto: String) -> bool:
	var m := inst.marcador
	return m._aviso_texto == texto and m._aviso_t <= m._aviso_dura

## (14) Lo que la escena diría hoy en la pista de ARMADA ("" si no diría nada).
func _texto_armada() -> String:
	if inst == null or not inst.has_method("_texto_pista_armada"):
		return "(la escena no compone la pista de ARMADA)"
	return str(inst.call("_texto_pista_armada"))

## (14) La pista de ARMADA con estos raíles que tocan (todos los demás, no).
func _armada_con(tocan: Dictionary) -> String:
	var antes: Dictionary = inst._reglas.tocan
	inst._reglas.tocan = tocan
	var t := _texto_armada()
	inst._reglas.tocan = antes
	return t

## (14) Todos los raíles que se completan apuntando, con el mismo sí o no.
func _todos_los_railes(si: bool) -> Dictionary:
	var d := {}
	for n: String in _idx:
		if not (n in UnaNoche.NO_SE_APUNTAN):
			d[n] = si
	return d

## (15) El nombre de la vista de la C que se está viendo.
func _nombre_vista() -> String:
	return "ÁBSIDE" if inst._camara_grande.fija else str(inst.VISTAS[inst.vista])

## (15) ¿Está puesto el panel plano de la prueba (el de `vela_2d`)?
func _panel_plano() -> bool:
	return bool(inst._vista.get("_noche"))

## (19) Por cuánto multiplica la sala la exposición de base ahora mismo.
func _luz_sala() -> float:
	var mn := inst._mundo_n
	return mn.entorno.tonemap_exposure / maxf(mn._base_exposicion, 0.0001)

## (19) Las velitas del candelero, como se ven: [velitas de hora con la llama
## encendida, si se ve la del alba, si luce la del alba].
func _velitas() -> Array:
	var c: Object = inst._mundo_n._candelero
	var nh: int = c.call("_horas_velitas")
	var llamas: MultiMesh = c.get("_mm_llamas")
	var cera: MultiMesh = c.get("_mm_cera")
	var encendidas := 0
	for k in nh:
		if llamas.get_instance_custom_data(1 + k).b < 0.5:
			encendidas += 1
	var se_ve := cera.get_instance_transform(1 + nh).basis.get_scale().y > 0.001
	var luce := llamas.get_instance_custom_data(1 + nh).b < 0.5
	return [encendidas, se_ve, luce]

## (19) La caja del candelero en píxeles de la ventana.
func _caja_px() -> Rect2:
	var c: Rect2 = inst._mundo_n.candelero_en_pantalla()
	var s: Vector2 = inst.get_viewport().get_visible_rect().size
	return Rect2(c.position * s, c.size * s)

## (19) Lo más que se separan dos cajas, borde a borde, en píxeles.
func _dif_cajas(a: Rect2, b: Rect2) -> float:
	return maxf(maxf(absf(a.position.x - b.position.x), absf(a.position.y - b.position.y)),
		maxf(absf(a.end.x - b.end.x), absf(a.end.y - b.end.y)))

## (19) ¿La punta de la llama cae dentro de la pantalla?
func _llama_dentro() -> bool:
	var l: Vector2 = inst._mundo_n.llama_en_pantalla()
	return l.x >= 0.0 and l.x <= 1.0 and l.y >= 0.0 and l.y <= 1.0

## Espera a que la campana deje de sonar (no carga mientras suena).
func _esperar_silencio() -> void:
	for _i in 120:
		if inst._reglas.sonando <= 0.0:
			return
		await _cuadro()

## La deja ARMADA a mano, como lo haría la mesa: entra en un raíl que la llena y
## lo completa. Si ya estaba llena por otro raíl, completa ese.
func _armar() -> bool:
	await _esperar_silencio()
	var r := inst._reglas
	if r.armada:
		return true
	if r.llena_por != "":
		inst._al_salir(Vector2.ZERO, int(_idx[r.llena_por]))
		return r.armada
	inst._al_entrar(int(_idx["orbita"]), 1.0)
	if r.llena_por == "orbita":
		inst._al_salir(Vector2.ZERO, int(_idx["orbita"]))
	return r.armada

## ESPACIO mantenido hasta que el lanzador está a tope, y suelto. Devuelve los
## segundos desde que se empieza a pulsar hasta que la bola sale del CAMPANARIO
## (−1 si no sale en 10 s).
func _lanzar_a_tope() -> float:
	var f0 := _cuadro_n
	var soltado := false
	for _i in 600:
		if not soltado:
			if inst.mesa.carga_lanzador >= 1.0:
				_tecla(KEY_SPACE, false)
				soltado = true
			else:
				_tecla(KEY_SPACE, true)
		await _cuadro()
		if soltado and not inst._bola_en_saque():
			return float(_cuadro_n - f0) / FPS
	_tecla(KEY_SPACE, false)
	return -1.0

## Espera a que se pierda la bola y vuelva otra al carril (sin piloto).
func _esperar_drenaje(tope_s: float) -> bool:
	var d0 := inst._reglas.drenajes
	for _i in int(tope_s * FPS):
		await _cuadro()
		if inst._reglas.drenajes > d0:
			break
	if inst._reglas.drenajes <= d0:
		return false
	for _i in 120:
		if _en_carril():
			return true
		await _cuadro()
	return _en_carril()

func _zona_bola() -> String:
	var g := inst.mesa as MesaGrande
	if g == null:
		return ""
	return g.zona_de(inst.mesa.bola_en_peligro().pos)

## Pone la cámara de juego como la dejaría la mesa sola en el ábside: así se ve si
## la noche siguiente empieza con ella en la nave o la hereda.
func _camara_arriba() -> void:
	inst._camara_grande.alta = 1.0
	inst._camara_grande.objetivo = 1.0
	inst._cam_t = 0.0
	inst._cam_x = 2.5

## Los textos del cartel de fin de una noche inventada: `h` horas, `parte` de las
## ánimas de la hora, sin alba, 10 s de noche, y `previo` como récord de quien juega
## (`persona`).
func _frases_fin(h: int, parte: float, previo: Dictionary, persona: String = "SONDA", alba_en: int = 0) -> PackedStringArray:
	var r := inst._reglas
	var alba_antes: int = r.horas_alba
	r.horas_cumplidas = h
	r.animas = parte * r.animas_por_hora
	r.alba = false
	# Con `alba_en`, una noche que amaneció en esa hora.
	if alba_en > 0:
		r.horas_alba = alba_en
		r.alba = true
	r.reloj = 10.0
	r.toques = 0
	var personas := {}
	if not previo.is_empty():
		personas[persona] = previo.duplicate()
	inst._records = {"personas": personas, "ultima": "", "tres_horas": false}
	inst._persona = persona
	inst._preparar_fin()
	r.horas_alba = alba_antes
	r.alba = false
	return inst._fin_parrafos.duplicate()

## La cabecera y los renglones de una grabación.
func _leer_csv(ruta: String) -> Dictionary:
	var cab: Dictionary = {}
	var filas: Array[PackedStringArray] = []
	var f := FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		return {"cab": cab, "filas": filas, "cerrada": false}
	var en_cuerpo := false
	var cerrada := false
	var n_lineas := 0
	while not f.eof_reached():
		var l := f.get_line()
		if l == "":
			continue
		if l.begins_with("# cerrada="):
			cerrada = true
			continue
		if not en_cuerpo:
			if l.begins_with("t;tramo;tipo"):
				en_cuerpo = true
			elif l.begins_with("# ") and l.find("=") > 0:
				var par := l.substr(2).split("=", true, 1)
				if not cab.has(par[0]):
					cab[par[0]] = par[1]
				n_lineas += 1 if par[0].begins_with("n.") else 0
			continue
		if l.begins_with("#"):
			continue
		filas.append(l.split(";"))
	f.close()
	return {"cab": cab, "filas": filas, "cerrada": cerrada, "n_claves": n_lineas}

func _cuenta(filas: Array[PackedStringArray], tipo: String, a: String = "") -> int:
	var n := 0
	for c in filas:
		if c.size() > 3 and c[2] == tipo and (a == "" or c[3] == a):
			n += 1
	return n

func _fila(filas: Array[PackedStringArray], tipo: String) -> PackedStringArray:
	for c in filas:
		if c.size() > 2 and c[2] == tipo:
			return c
	return PackedStringArray()

## Una grabación inventada de una persona, con `noches` noches acabadas.
func _grabacion_falsa(ruta: String, persona: String, noches: int, segundos: float, horas: int) -> void:
	var lineas := PackedStringArray(["# cascabel-cripta-prueba 1", "# sesion=20991231-235959",
		"# persona=%s" % persona, "# modo=noche", "# juego=una_noche", "# automatico=0",
		"t;tramo;tipo;a;b;c;campana"])
	for i in noches:
		var clave := "noche%d" % (i + 1)
		lineas.append("0.0000;%s;tramo_ini;noche;0;;0" % clave)
		lineas.append("%.4f;%s;n_fin;%.1f;%d;0;0" % [segundos, clave, segundos, horas])
		lineas.append("%.4f;%s;tramo_fin;vela;%.1f;0;0" % [segundos, clave, segundos])
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	f.store_string("\n".join(lineas) + "\n")
	f.close()

## (27) Una grabación inventada con su `# huella=` ("" = sin esa línea) y una noche
## acabada de `horas` en `segundos`.
func _grabacion_huella(ruta: String, persona: String, huella: String, segundos: float, horas: int) -> void:
	var lineas := PackedStringArray(["# cascabel-cripta-prueba 1", "# sesion=20991231-235959",
		"# persona=%s" % persona, "# modo=noche", "# juego=una_noche", "# automatico=0"])
	if huella != "":
		lineas.append("# huella=%s" % huella)
	lineas.append("t;tramo;tipo;a;b;c;campana")
	lineas.append("0.0000;noche1;tramo_ini;noche;0;;0")
	lineas.append("%.4f;noche1;n_fin;%.1f;%d;0;0" % [segundos, segundos, horas])
	lineas.append("%.4f;noche1;tramo_fin;vela;%.1f;0;0" % [segundos, segundos])
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	f.store_string("\n".join(lineas) + "\n")
	f.close()

## (26) ¿La portada, sin noche, con su cartel, y sin .csv nuevo (había `n`)?
func _sigue_en_portada(n: int) -> bool:
	return inst._estado == Prueba.Estado.QUIEN and inst._vista.hay_cartel() \
		and inst._vista._titulo == "UNA NOCHE" and _csvs().size() == n

## (26) Llega a la portada desde el cartel de fin con un error SIN LEER y con
## `[ayuda] espera_portada` = `ep` en los últimos números buenos: la portada con `ep`,
## pasada su espera, la D (la noche, con esos números); el fichero se estropea con
## `roto` (y `ep`); la vela se apaga y ESC. Devuelve si llegó a la portada con el error.
func _llegar_con_error(ep: String, roto: Dictionary) -> bool:
	_escribir_cfg({"ayuda.espera_portada": ep})
	inst._ir_a_quien()
	await _cuadros(int(ceil(float(ep) * FPS)) + 3)
	var juega := await _pulsar_y_jugar(KEY_D, 2) > 0
	var malo := roto.duplicate()
	malo["ayuda.espera_portada"] = ep
	_escribir_cfg(malo)
	var fin := await _fin_admitido()
	await _pulsar(KEY_ESCAPE)
	return juega and fin and _portada_con(inst._error_cfg) and is_equal_approx(float(inst.get("_espera_portada")), float(ep))

## (21) Apaga la vela de la noche que se está jugando y espera al cartel de fin con
## las teclas ya admitidas. Devuelve si ha llegado (sin noche en juego, no apaga).
func _fin_admitido() -> bool:
	if not _jugando():
		return false
	inst._reglas.apagar_ya()
	for _i in 300:
		await _cuadro()
		if inst._estado == Prueba.Estado.FIN and not inst._fin_corre and inst._vista.hay_cartel():
			break
	await _cuadros(2)
	return inst._estado == Prueba.Estado.FIN and not inst._fin_corre and inst._fin_cartel \
		and inst._vista.hay_cartel()

## (21) Pulsa `k` y mira hasta `n` fotogramas si ya se juega, con la bola en el
## carril. Devuelve en cuántos fotogramas (−1 si no ha empezado).
func _pulsar_y_jugar(k: Key, n: int) -> int:
	_tecla(k, true)
	var en := -1
	for i in n:
		await _cuadro()
		if _jugando() and _en_carril():
			en = i + 1
			break
	_tecla(k, false)
	await _cuadro()
	return en

## (21) Los fotogramas de `[fin] espera`, la espera del cartel que acaba de retener.
func _fotos_espera() -> int:
	return int(ceil(float(inst._fin_espera) * FPS))

## (21) Deja pasar sin pulsar nada la espera del cartel que acaba de retener, o de la
## portada que avisa al llegar (sus fotogramas y tres de margen): la pulsación
## siguiente ya no se traga.
func _pasar_la_espera() -> void:
	await _cuadros(_fotos_espera() + 3)

## (21) ¿La portada, enseñando `err` una vez, en su párrafo de «se juega con los
## últimos buenos», y con el pie de corregir?
func _portada_con(err: String) -> bool:
	return inst._estado == Prueba.Estado.QUIEN and inst._vista.hay_cartel() \
		and inst._vista._titulo == "UNA NOCHE" and err != "" and _veces_en_cartel(err) == 1 \
		and _hay_parrafo(SE_JUEGA_CON_BUENOS) and inst._vista._pie == UnaNoche.PIE_ERROR

## (21) La portada con el fichero bien (con `cambios`) y la D: una noche como DANIEL.
## Devuelve si se juega.
func _noche_bien(cambios: Dictionary = {}) -> bool:
	_escribir_cfg(cambios)
	inst._ir_a_quien()
	await _cuadros(2)
	return await _pulsar_y_jugar(KEY_D, 2) > 0

## (21) El cartel que hay en pantalla y el estado del fin, para los mensajes.
func _foto_cartel() -> String:
	return "estado %s, cartel %s, _fin_cartel %s, _fin_corre %s, «%s» %s, pie «%s», opciones %s" % [
		str(Prueba.Estado.find_key(inst._estado)), str(inst._vista.hay_cartel()), str(inst._fin_cartel),
		str(inst._fin_corre), inst._vista._titulo, str(_parrafos()), inst._vista._pie, str(inst._vista._opciones)]

## (a) y (22) Escribe el texto de portada de la sonda, en su propio fichero.
func _escribir_portada(texto: String) -> void:
	var f := FileAccess.open(PORTADA_SONDA, FileAccess.WRITE)
	f.store_string(texto)
	f.close()

## (22) Lo que dice un interruptor de numeros.cfg a través del mundo de la demo (que es
## por donde lo preguntan los módulos de la sala). null si el mundo no sabe contestar.
func _interruptor(apartado: String, clave: String, por_defecto: bool) -> Variant:
	if inst == null or inst._mundo_n == null or not inst._mundo_n.has_method("interruptor"):
		return null
	return inst._mundo_n.call("interruptor", apartado, clave, por_defecto)

## (22) ¿Se está pintando la penumbra del bloque «CAMPANA MAYOR» (abajo a la izquierda)?
## Es la única que lleva su rectángulo, y la dibuja `_dibujar_campana`.
func _bloque_campana_pintado() -> bool:
	var m := inst.marcador
	var lienzo: Vector2 = m.size
	var x0: float = Marcador.MARGEN
	var y0: float = lienzo.y - Marcador.ABAJO - 19.0 - 9.0
	var w: float = m._ancho_esquina(lienzo)
	for v: Vector4 in m._cajas:
		if absf(v.x - x0) < 0.5 and absf(v.y - y0) < 0.5 and absf(v.z - w) < 0.5 and absf(v.w - 30.0) < 0.5:
			return true
	return false

## (a) y (22) Lo que mide el cartel que se pinta ahora, como lo cuenta `_dibujar_cartel`
## (copiado de su cuenta: si cambia, esto se tiene que parecer). Se compara con el alto
## del lienzo: pasado, el cartel se sale por abajo.
func _alto_del_cartel() -> float:
	var v := inst._vista
	var titulos: PackedStringArray = v._renglones(v._letra_titulo, v.TITULO, v._titulo, v.ANCHO_TEXTO)
	var alto: float = v.RELLENO + 26.0 * float(titulos.size()) + 6.0
	for pa in v._parrafos:
		var ls: PackedStringArray = v._renglones(v._letra_texto, v.MED, pa, v.ANCHO_TEXTO)
		alto += v.RENGLON * float(ls.size()) + 7.0
	var tecla_ancho := 0.0
	for op in v._opciones:
		tecla_ancho = maxf(tecla_ancho, v._ancho(v._letra_nombre, v.PEQ + 1, op[0]))
	var x_op := maxf(tecla_ancho + 14.0, 24.0) + 12.0
	if not v._opciones.is_empty():
		alto += 14.0
		for op in v._opciones:
			var cab: PackedStringArray = v._renglones(v._letra_nombre, v.MED, op[1], v.ANCHO_TEXTO - x_op)
			var expl := PackedStringArray()
			if op[2] != "":
				expl = v._renglones(v._letra_texto, v.DESC, op[2], v.ANCHO_TEXTO - x_op)
			alto += 18.0 * float(cab.size()) + v.RENGLON_DESC * float(expl.size()) + 9.0
	if v._pie != "":
		alto += 22.0
	return alto + v.RELLENO - 9.0

## (a) y (22) La portada con `texto` en el fichero de la sonda, con los números de `BASE`:
## los párrafos que enseña.
func _portada_con_texto(texto: String) -> PackedStringArray:
	_escribir_portada(texto)
	inst._ruta_portada = PORTADA_SONDA
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(3)
	return _parrafos().duplicate()

## (22) Una noche de INVITADO con los interruptores de HOY (`hoy`: los de numeros.cfg) o
## con los del 7-dic (los de `BASE`), y lo que hace cada uno. Acaba en la portada.
func _interruptores(hoy: bool, cambios: Dictionary) -> void:
	var que := "de hoy" if hoy else "del 7-dic"
	var al_reves := not hoy
	_escribir_cfg(cambios)
	inst._ruta_portada = UnaNoche.RUTA_PORTADA
	inst._ir_a_quien()
	await _cuadros(3)
	await _pulsar(KEY_O)
	await _cuadros(3)
	_ok(_jugando() and inst._persona == "INVITADO" and inst._con_pistas,
		"(22) con los interruptores %s, la O empieza una noche de INVITADO, con pistas (%s, %s)" % [que, inst._persona, str(inst._con_pistas)])
	# --- llegan a la escena
	_ok(inst._pistas_campana == al_reves and inst._letrero_campana == al_reves and inst._segundos_vela == al_reves,
		"(22) %s: pistas_campana, letrero_campana y segundos_vela llegan a la escena: se esperaba %s en los tres y salió %s, %s, %s" % [
		que, str(al_reves), str(inst._pistas_campana), str(inst._letrero_campana), str(inst._segundos_vela)])
	_ok(inst.marcador.con_campana == al_reves,
		"(22) %s: el marcador sabe si lleva el bloque de la campana: se esperaba %s y salió %s" % [que, str(al_reves), str(inst.marcador.con_campana)])
	# --- las pistas: con pistas_campana en false solo salen la de lanzar y el aviso del alba
	inst._pistas_dadas.clear()
	inst._pistas_cola.clear()
	for tx: String in [UnaNoche.PISTA_CARGA, UnaNoche.PISTA_ARMADA, UnaNoche.PISTA_TOQUE, UnaNoche.PISTA_BOLA,
			UnaNoche.PISTA_ANIMA, P_LANZAR]:
		inst._pista(tx)
	inst._pista(UnaNoche.AVISO_ALBA, true)
	var dadas := PackedStringArray()
	for k in inst._pistas_dadas:
		dadas.append(str(k))
	_dato("(22) %s: pistas que entran de las siete: %s" % [que, str(dadas)])
	if hoy:
		_ok(dadas.size() == 2 and dadas.has(P_LANZAR) and dadas.has(P_ALBA),
			"(22) con pistas_campana = false solo entran la de lanzar y el aviso del alba; entraron %s" % str(dadas))
	else:
		_ok(dadas.size() == 7 and dadas.has(UnaNoche.PISTA_CARGA) and dadas.has(UnaNoche.PISTA_ARMADA)
			and dadas.has(UnaNoche.PISTA_TOQUE) and dadas.has(UnaNoche.PISTA_BOLA) and dadas.has(UnaNoche.PISTA_ANIMA),
			"(22) con pistas_campana = true entran las siete (las cinco de la campaña, la de lanzar y el aviso del alba); entraron %s" % str(dadas))
	inst._quitar_pistas()
	inst._pistas_dadas.clear()
	# --- el bloque de la campana, abajo a la izquierda
	inst.marcador.queue_redraw()
	await _cuadros(3)
	_ok(_bloque_campana_pintado() == al_reves,
		"(22) %s: el bloque «CAMPANA MAYOR» %s: se esperaba %s y salió %s" % [
		que, "se pinta" if al_reves else "no se pinta", str(al_reves), str(_bloque_campana_pintado())])
	# --- los «+N s» y «−N s» de la vela; «HORA n CUMPLIDA» y «ALBA» se quedan
	_destellos_dibujados.clear()
	_mirar_destellos = true
	inst._vista.destello("+16 s", Color.WHITE)
	inst._noche.vela_golpe.emit(-3.0)
	inst._vista.destello("HORA 1 CUMPLIDA", Color.WHITE)
	inst._vista.destello("ALBA", Color.WHITE)
	await _cuadros(6)
	_mirar_destellos = false
	_dato("(22) %s: destellos que se llegaron a dibujar: %s" % [que, str(_destellos_dibujados.keys())])
	_ok(_destellos_dibujados.has("HORA 1 CUMPLIDA") and _destellos_dibujados.has("ALBA"),
		"(22) %s: «HORA 1 CUMPLIDA» y «ALBA» se dibujan siempre: %s" % [que, str(_destellos_dibujados.keys())])
	_ok(_destellos_dibujados.has("+16 s") == al_reves and _destellos_dibujados.has("−3 s") == al_reves,
		"(22) %s: «+16 s» y «−3 s» %s: salió %s" % [que, "se dibujan" if al_reves else "no se dibujan", str(_destellos_dibujados.keys())])
	# --- la campanilla del candelero, y lo que dicen los módulos de la sala
	var cand: Object = inst._mundo_n._candelero
	_ok(cand != null and bool(cand.get("campanilla")) == al_reves,
		"(22) %s: [sala] campanilla llega al candelero: se esperaba %s" % [que, str(al_reves)])
	if cand != null and cand.has_method("esquila_a_la_vista"):
		var a_la_vista: bool = bool(cand.call("esquila_a_la_vista"))
		if hoy:
			_ok(not a_la_vista, "(22) con campanilla = false la campanilla no está a la vista (esquila_a_la_vista() = %s)" % str(a_la_vista))
		elif _candelero_se_ve():
			_ok(a_la_vista, "(22) con campanilla = true, y el candelero a la vista, la campanilla está a la vista (esquila_a_la_vista() = %s)" % str(a_la_vista))
		else:
			_dato("(22) NO COMPROBADO: con campanilla = true el candelero no se ve en esta vista, así que no se puede pedir que la campanilla esté a la vista")
	else:
		_ok(false, "(22) %s: falta `candelero.esquila_a_la_vista()` (la escribe DISCO): sin ella no se comprueba que la campanilla se esconde" % que)
	var v_disco: Variant = _interruptor("sala", "disco", al_reves)
	var v_bocas: Variant = _interruptor("sala", "bocas_arden", al_reves)
	var v_camp: Variant = _interruptor("sala", "campanilla", hoy)
	_ok(v_disco != null and v_disco == hoy and v_bocas == hoy and v_camp == al_reves,
		"(22) %s: el mundo contesta lo que dice numeros.cfg en [sala]: disco %s, bocas_arden %s y campanilla %s; se esperaba %s, %s y %s" % [
		que, str(v_disco), str(v_bocas), str(v_camp), str(hoy), str(hoy), str(al_reves)])
	# --- cómo se ve, con la mesa jugando un rato
	await _segundos(1.5)
	await _capturar("interruptores_hoy" if hoy else "interruptores_7dic")
	await _a_la_portada()

## (23) ¿Cuántos de `nombres` hay en lo oído?
func _cuantos_oidos(nombres: Array) -> int:
	var n := 0
	for o in inst._son.oidos:
		if o in nombres:
			n += 1
	return n

## (23) Una noche de INVITADO con el sonido de cripta (`cambios` lleva `[sonido] cripta`
## = true y la llamada a 2 s): cada suceso de la campana, forzado a mano como en (e),
## suena con su nombre, y lo que retira no suena. Acaba en la portada.
func _sonido_cripta(cambios: Dictionary) -> void:
	_escribir_cfg(cambios)
	inst._ruta_portada = UnaNoche.RUTA_PORTADA
	inst._ir_a_quien()
	await _cuadros(3)
	await _pulsar(KEY_O)
	await _cuadros(3)
	var son: SonidoNoche = inst._son
	var r := inst._reglas
	var piloto_antes: bool = inst.piloto
	inst.piloto = false
	# Todos con un valor distinto del que el sonido trae de serie: si una línea de
	# `_aplicar_numeros` faltara, aquí se vería.
	_ok(_jugando() and son.cripta and son.llamada_cada_s == 2.0 and not son.latido_en_saque
		and not son.llamada_arriba and son.llamada_db == -4.0 and son.ensena_db == 1.5 and son.agache_db == -5.0,
		"(23) los siete números de [sonido] llegan al sonido: cripta %s, llamada_cada_s %s, llamada_db %s, llamada_arriba %s, latido_en_saque %s, ensena_db %s, agache_db %s" % [
		son.cripta, son.llamada_cada_s, son.llamada_db, son.llamada_arriba, son.latido_en_saque, son.ensena_db, son.agache_db])
	# --- cargar: el golpe de carga, y no el tintín que subía de tono
	await _esperar_silencio()
	son.oidos.clear()
	inst._al_entrar(int(_idx["orbita"]), 1.0)
	_ok("carga" in son.oidos and not ("esquila_carga" in son.oidos),
		"(23) al cargar suena «carga» y no «esquila_carga»: %s" % str(son.oidos))
	# --- armarse: el tintín de hoy, como el 7-dic
	inst._al_salir(Vector2.ZERO, int(_idx["orbita"]))
	_ok(r.armada and "esquila_armada" in son.oidos, "(23) al armarse suena esquila_armada: %s" % str(son.oidos))
	# --- la llamada calla en el saque (la bola está en el carril)
	_ok(r.en_saque and _en_carril(), "(23) la bola espera en el carril")
	var l0 := son.llamadas
	await _segundos(2.6)
	_ok(son.llamadas == l0 and r.armada,
		"(23) con la campana lista y la bola en el carril, la llamada calla (%d llamadas en 2,6 s)" % (son.llamadas - l0))
	_ok(son.latido_calla(r.en_saque), "(23) con latido_en_saque = false y la bola en el saque, el latido de la vela baja calla")
	# --- fuera del saque, repite a los 2 s. El fichero trae `llamada_arriba` en false
	# (para ver que llega); la bola, al salir del CAMPANARIO, cae arriba, así que primero
	# se mide con el interruptor en true, como siempre, y después, en false, que calla arriba.
	var sale := await _lanzar_a_tope()
	son.llamada_arriba = true
	l0 = son.llamadas
	var f_llamada := -1
	for i in int(3.0 * FPS):
		await _cuadro()
		if son.llamadas > l0:
			f_llamada = i + 1
			break
		if not r.armada or r.en_saque:
			break
	if r.armada and not r.en_saque or f_llamada > 0:
		var vl: AudioStreamPlayer = son._rueda_campanas[(son._sig_campana - 1 + son._rueda_campanas.size()) % son._rueda_campanas.size()]
		var db_llamada: float = float(SonidoNoche.AJUSTES_NOCHE["esquila_armada"]["db"]) + son.esquila_db - 4.0
		_ok(sale > 0.0 and f_llamada > 0 and f_llamada <= int(2.0 * FPS) + 3 and is_equal_approx(vl.volume_db, db_llamada),
			"(23) fuera del saque, la campana lista repite su tintín a los 2 s, con llamada_db -4: %d fotogramas, %s dB (quiere %s)" % [
			f_llamada, vl.volume_db, db_llamada])
		_ok(not son.latido_calla(r.en_saque), "(23) fuera del saque el latido de la vela baja no calla")
	else:
		_dato("(23) NO COMPROBADO: la llamada fuera del saque (la bola tocó la campana o volvió al saque antes de los 2 s)")
	# Y con `llamada_arriba` en false: mientras la bola sigue arriba con la campana lista,
	# calla. Se cuentan los fotogramas seguidos arriba; lo que llama en un fotograma se
	# decidió con la bola donde estaba en el de antes.
	son.llamada_arriba = false
	l0 = son.llamadas
	var arriba_seguidos := 0
	var llamo_arriba := false
	var arriba_antes := inst._bola_arriba()
	for i in int(3.0 * FPS):
		await _cuadro()
		if son.llamadas > l0:
			llamo_arriba = arriba_antes
			break
		arriba_antes = inst._bola_arriba()
		if not r.armada or r.en_saque or not arriba_antes:
			break
		arriba_seguidos += 1
	if arriba_seguidos > int(2.0 * FPS) + 3 or llamo_arriba:
		_ok(not llamo_arriba, "(23) con llamada_arriba = false, la bola arriba %.1f s seguidos con la campana lista y la llamada calla" % (
			float(arriba_seguidos) / FPS))
	else:
		_dato("(23) NO COMPROBADO: la llamada calla arriba (la bola no siguió arriba 2 s con la campana lista: %d fotogramas)" % arriba_seguidos)
	# De vuelta a true: lo de abajo (la llamada con la campana sin armar) se mide con la bola
	# esté donde esté, y casi todo su tiempo fuera del saque lo pasa arriba.
	son.llamada_arriba = true
	# --- la soga: lista, y se entra en un raíl que la toca
	await _armar()
	son.oidos.clear()
	inst._al_entrar(int(_idx["cometa"]), 1.0)
	var vs: AudioStreamPlayer = son._rueda_ensena[(son._sig_ensena - 1 + son._rueda_ensena.size()) % son._rueda_ensena.size()]
	var db_soga: float = float(SonidoNoche.AJUSTES_CRIPTA["soga_tensa"]["db"]) + 1.5
	_ok(_cuantos_oidos(["soga_tensa"]) == 1 and is_equal_approx(vs.volume_db, db_soga),
		"(23) con la campana lista, entrar en la COMETA suena soga_tensa, una vez y con ensena_db 1,5: %s · %s dB (quiere %s)" % [
		str(son.oidos), vs.volume_db, db_soga])
	inst._al_fallar(int(_idx["cometa"]), "r_fail")
	_ok(_cuantos_oidos(["rail_fallado"]) == 1 and _cuantos_oidos(["soga_tensa"]) == 1 and r.armada,
		"(23) fallar ese raíl suena rail_fallado, una vez y sin otra soga, y la campana sigue lista: %s" % str(son.oidos))
	# Un raíl que NO la toca: sin soga.
	son.oidos.clear()
	inst._al_entrar(int(_idx["altar"]), 1.0)
	inst._al_fallar(int(_idx["altar"]), "r_fail")
	_ok(_cuantos_oidos(["soga_tensa", "rail_fallado"]) == 0,
		"(23) entrar y fallar el ALTAR, que no toca la campana, no suena a soga: %s" % str(son.oidos))
	# --- el toque: campanada de su talla, el agache y el chorro medio segundo después
	var toques: Array = []
	var al_tocar := func(_rail: String, _soltado: float, segundos: float) -> void: toques.append(segundos)
	r.campana_tocada.connect(al_tocar)
	son.oidos.clear()
	inst._al_entrar(int(_idx["cometa"]), 1.0)
	inst._al_salir(Vector2.ZERO, int(_idx["cometa"]))
	r.campana_tocada.disconnect(al_tocar)
	var seg := float(toques[0]) if toques.size() == 1 else -1.0
	var talla := son.talla(seg)
	var campanada: String = {"chico": "campanada_chica", "mediano": "campanada_mediana", "grande": "campanada_grande"}[talla]
	_dato("(23) el toque dio %.2f s de vela: talla %s · oídos %s" % [seg, talla, str(son.oidos)])
	_ok(seg > 0.0 and campanada in son.oidos and son.agache_ahora() == -5.0
		and son.chorro_pendiente() == "chorro_" + talla,
		"(23) al tocar: %s, los golpes de la mesa a -5 dB (agache_db) y el chorro esperando (agache %s, chorro «%s»)" % [
		campanada, son.agache_ahora(), son.chorro_pendiente()])
	await _cuadros(int(0.5 * FPS) - 3)
	_ok(not (("chorro_" + talla) in son.oidos), "(23) el chorro no suena antes del medio segundo: %s" % str(son.oidos))
	await _cuadros(6)
	_ok(("chorro_" + talla) in son.oidos and _cuantos_oidos(["chorro_chico", "chorro_mediano", "chorro_grande"]) == 1,
		"(23) medio segundo después, un chorro de cascabeles, chorro_%s: %s" % [talla, str(son.oidos)])
	await _segundos(0.6)
	_ok(son.agache_ahora() == 0.0, "(23) pasado el arranque de la campanada, el agache se acaba (%s)" % son.agache_ahora())
	# --- el repique crece: granos encima de cada golpe que suma
	son.oidos.clear()
	inst._golpe("bumper", 0)
	var granos := SonidoNoche.granos_de(r.repique)
	_ok(("repique_%d" % granos) in son.oidos, "(23) un golpe que suma (repique %.0f) lleva repique_%d: %s" % [r.repique, granos, str(son.oidos)])
	inst._golpe("bumper", 0)
	_ok(_cuantos_oidos(["repique_1", "repique_2", "repique_3", "repique_4", "repique_5"]) == 1,
		"(23) otro golpe en el mismo fotograma no lleva granos (hueco de 0,25 s): %s" % str(son.oidos))
	await _segundos(0.3)
	inst._golpe("bumper", 0)
	_ok(_cuantos_oidos(["repique_1", "repique_2", "repique_3", "repique_4", "repique_5"]) == 2
		and ("repique_%d" % SonidoNoche.granos_de(r.repique)) in son.oidos,
		"(23) pasado el hueco, el golpe siguiente lleva repique_%d (repique %.0f): %s" % [
		SonidoNoche.granos_de(r.repique), r.repique, str(son.oidos)])
	# --- la bola perdida: el pozo y el derrame de su talla, no el «drenaje»
	if _en_carril():
		await _lanzar_a_tope()
	var perdidos: Array = []
	var al_derramar := func(perdido: float) -> void: perdidos.append(perdido)
	r.derramado.connect(al_derramar)
	son.oidos.clear()
	var drena := await _esperar_drenaje(90.0)
	r.derramado.disconnect(al_derramar)
	if drena and perdidos.size() >= 1:
		var p := float(perdidos[0])
		var derr := "derrame_" + SonidoNoche.talla_derrame(p)
		_ok("pozo" in son.oidos and not ("drenaje" in son.oidos) and (p < SonidoNoche.DERRAME_MIN or derr in son.oidos),
			"(23) bola perdida (se derraman %.0f): pozo y %s, y no el «drenaje»: %s" % [p, derr, str(son.oidos)])
	else:
		_ok(false, "(23) se pierde la bola sin piloto en 90 s (drena %s, derrames %s)" % [str(drena), str(perdidos)])
	# La vigilancia de cada fotograma (`_vigilar`): en todo el bloque, que tiene ratos con la
	# campana sin armar y la bola fuera del saque, la cuenta de la llamada no ha corrido sin ella.
	_ok(_llamada_sin_lista == 0,
		"(23) la cuenta de la llamada solo corre con la campana lista: %d fotogramas corriendo sin ella" % _llamada_sin_lista)
	inst.piloto = piloto_antes
	son.oidos.clear()
	await _a_la_portada()

## (24) Una noche de INVITADO con la mesa de cripta, jugada por el piloto unos segundos:
## los seis números llegan, los golpes suenan con su nombre (y ninguno del 2D), la pala
## suena al pulsar, el aire suena a su volumen y la llama con la vela. Acaba en la portada.
func _sonido_mesa(cambios: Dictionary) -> void:
	_escribir_cfg(cambios)
	inst._ruta_portada = UnaNoche.RUTA_PORTADA
	inst._ir_a_quien()
	await _cuadros(3)
	_ok(not inst._son.bucle_suena("aire_sala_bucle") and inst._son.mudo,
		"(24) en la portada, con la mesa de cripta en el fichero, el aire calla")
	await _pulsar(KEY_O)
	await _cuadros(3)
	var son: SonidoNoche = inst._son
	_ok(_jugando() and son.cripta and son.mesa_cripta and son.braseros_afinados and son.mesa_db == -2.0
		and son.pala_db == -4.5 and son.sala_db == 3.0 and son.tope_rafaga == 5,
		"(24) los seis números de la mesa llegan al sonido: mesa_cripta %s, braseros_afinados %s, mesa_db %s, pala_db %s, sala_db %s, tope_rafaga %s" % [
		son.mesa_cripta, son.braseros_afinados, son.mesa_db, son.pala_db, son.sala_db, son.tope_rafaga])
	_ok(son.agache_hora and son.aire_calla_al_final and son.primera_bola_suena and son.dianas_sueltas
		and son.campanada_por_valor,
		"(24) las cinco opciones del 17-dic llegan al sonido: agache_hora %s, aire_calla_al_final %s, primera_bola_suena %s, dianas_sueltas %s, campanada_por_valor %s" % [
		son.agache_hora, son.aire_calla_al_final, son.primera_bola_suena, son.dianas_sueltas, son.campanada_por_valor])
	# Con primera_bola_suena, la primera bola de esta noche ya ha sonado al empezar.
	_ok("bola_nueva" in son.oidos,
		"(24) con primera_bola_suena, la primera bola de la noche suena al empezar: %s" % str(son.oidos))
	var piloto_antes: bool = inst.piloto
	inst.piloto = true
	var vistos := {}
	var aire_frames := 0
	var aire_vol_mal := 0
	var llama_mal := 0
	var llama_antes := false
	var f := 0
	while f < 60 * 25 and _jugando():
		await _cuadro()
		f += 1
		for o in son.oidos:
			vistos[o] = int(vistos.get(o, 0)) + 1
		son.oidos.clear()
		if son.bucle_suena("aire_sala_bucle"):
			aire_frames += 1
			if not is_equal_approx(son._v_aire.volume_db, -22.9 + 3.0):
				aire_vol_mal += 1
		# El fotograma en que la vela cambia no cuenta: la sonda puede verla un fotograma
		# antes de que la escena le pregunte al sonido (se mide: pasó 1 vez en 5 vueltas).
		var quiere_llama: bool = inst._reglas.encendida and not inst._reglas.terminada
		if son.bucle_suena("llama_bucle") != quiere_llama and f > 2 and quiere_llama == llama_antes:
			llama_mal += 1
		llama_antes = quiere_llama
	_dato("(24) con la mesa de cripta, en %d fotogramas del piloto: %s; saltados por el tope %d %s" % [f, str(vistos),
		son.saltados, str(son.saltados_por)])
	var del_2d := PackedStringArray()
	for n in vistos:
		if n in SonidoNoche.CALLADOS_MESA or SonidoNoche.CAMBIOS_MESA.has(n):
			del_2d.append(n)
	_ok(del_2d.is_empty(), "(24) jugando con la mesa de cripta no suena ningún golpe del 2D: %s" % str(del_2d))
	_ok(vistos.has("pala_pulsar") and vistos.has("rail_entrar") and vistos.has("lanzador"),
		"(24) suenan la pala, la entrada a un raíl y el lanzador: %s" % str(vistos.keys()))
	var piezas := 0
	for n in vistos:
		if n in SonidoNoche.MESA_CRIPTA and not (n in ["pala_pulsar", "rail_entrar", "lanzador", "saque",
				"aire_sala_bucle", "llama_bucle"]):
			piezas += 1
	_ok(piezas >= 2 and not vistos.has("brasero_sin_nota") and not vistos.has("incensario_sin_nota"),
		"(24) suenan al menos dos piezas más, y con braseros_afinados ningún brasero ni incensario sin nota (%d piezas)" % piezas)
	_ok(aire_frames >= f - 3 and aire_vol_mal == 0,
		"(24) el aire suena toda la noche (%d de %d fotogramas) a -22,9 + sala_db 3 (%d fotogramas a otro volumen)" % [aire_frames, f, aire_vol_mal])
	_ok(llama_mal == 0, "(24) la llama suena justo cuando la vela está encendida (%d fotogramas que no)" % llama_mal)
	inst.piloto = piloto_antes
	son.oidos.clear()
	await _a_la_portada()

## (28) La mesa de cripta DE SERIE (las cinco opciones del 17-dic en false), sin piloto: la
## primera bola de la noche sale callada; al perder una bola, la siguiente suena; y con el
## cartel del final el aire sigue. Después, con `aire_calla_al_final`: el aire se funde con
## el cartel, a poco más de un segundo ha callado, y con ENTER (otra noche) vuelve. Nada
## espera a la suerte: la bola se pierde a mano y la noche se acaba con `apagar_ya`.
func _de_serie_y_aire_final() -> void:
	var mesa_si := {"sonido.cripta": "true", "sonido.mesa_cripta": "true"}
	inst._son.oidos.clear()
	var juega := await _noche_bien(mesa_si)
	_ok(juega, "(28) con la mesa de cripta de serie se empieza una noche: %s" % _foto_cartel())
	if not juega:
		await _a_la_portada()
		return
	var son: SonidoNoche = inst._son
	_ok(son.cripta and son.mesa_cripta and not son.primera_bola_suena and not son.aire_calla_al_final,
		"(28) la noche va con la mesa de cripta y las opciones de serie (primera_bola_suena %s, aire_calla_al_final %s)" % [
		son.primera_bola_suena, son.aire_calla_al_final])
	# (a) La bola espera en el carril (nadie la lanza): en este rato no se sirve otra.
	await _cuadros(30)
	_ok(not ("bola_nueva" in son.oidos) and _en_carril(),
		"(28) de serie, la primera bola de la noche sale callada (sin bola_nueva en 30 fotogramas): %s" % str(son.oidos))
	# (b) Se pierde la bola a mano: por debajo del drenaje, fuera del carril.
	son.oidos.clear()
	var d0: int = inst._reglas.drenajes
	var b := inst.mesa.bolas[0]
	b.en_carril = false
	b.pos = Vector2(200.0, inst.mesa.p.y_drenaje + 20.0)
	b.vel = Vector2(0.0, 300.0)
	var servida := false
	for _i in 600:
		await _cuadro()
		if inst._reglas.drenajes > d0 and _en_carril():
			servida = true
			break
	_ok(servida and "bola_nueva" in son.oidos,
		"(28) de serie, al perder una bola la siguiente suena al servirla (servida %s, drenajes %d → %d): %s" % [
		servida, d0, inst._reglas.drenajes, str(son.oidos)])
	# (c) De serie, con el cartel del final delante el aire sigue sonando, como siempre.
	var fin := await _hasta_el_cartel()
	_ok(fin[0] and fin[1] == 0 and fin[2] and not fin[3] and fin[4] and not fin[5],
		"(28) de serie, con el cartel del final el aire sigue sonando sin fundirse (cartel %s; a oscuras fundiendo %d fotogramas; con el cartel: suena %s, fundiendo %s; a 1,2 s: suena %s, fundiendo %s)" % fin)
	await _a_la_portada()
	# (d) Con `aire_calla_al_final`: el aire se funde con el cartel y luego calla.
	var con_opcion := mesa_si.duplicate()
	con_opcion["sonido.aire_calla_al_final"] = "true"
	juega = await _noche_bien(con_opcion)
	son = inst._son
	_ok(juega and son.aire_calla_al_final, "(28) con aire_calla_al_final se empieza una noche (opción %s)" % son.aire_calla_al_final)
	if not juega:
		await _a_la_portada()
		return
	await _cuadros(10)
	var aire_jugando := son.bucle_suena("aire_sala_bucle") and not son.aire_fundiendo()
	fin = await _hasta_el_cartel()
	_ok(aire_jugando and fin[0] and fin[1] == 0 and fin[2] and fin[3] and not fin[4] and not fin[5],
		"(28) con aire_calla_al_final: jugando suena sin fundirse (%s); con la sala a oscuras no se funde (%d fotogramas); con el cartel suena y se está fundiendo (%s, %s) y a 1,2 s ha callado (suena %s, fundiendo %s) · cartel %s" % [
		aire_jugando, fin[1], fin[2], fin[3], fin[4], fin[5], fin[0]])
	# ENTER (otra noche), cuando el cartel admite teclas: el aire vuelve entero.
	for _i in 600:
		if not inst._fin_corre:
			break
		await _cuadro()
	var otra := await _pulsar_y_jugar(KEY_ENTER, 30) > 0
	await _cuadros(5)
	_ok(otra and son.bucle_suena("aire_sala_bucle") and not son.aire_fundiendo(),
		"(28) con aire_calla_al_final, ENTER (otra noche) y el aire vuelve a sonar (otra noche %s, suena %s, fundiendo %s)" % [
		otra, son.bucle_suena("aire_sala_bucle"), son.aire_fundiendo()])
	son.oidos.clear()
	await _a_la_portada()

## (29) Las luces de las mejoras que se ven: con `solo_sitios`, los sitios encendidos;
## si no, todo lo que tenga creado el módulo de dibujo. −1 si no hay módulo.
func _luces_mejoras(solo_sitios: bool) -> int:
	var mod: Object = inst._mundo_n.get("_mejoras")
	if mod == null:
		return -1
	var n := 0
	if solo_sitios:
		var sitios: Dictionary = mod.get("_sitios")
		for k in sitios:
			for mi in sitios[k]:
				if is_instance_valid(mi) and mi.visible:
					n += 1
	else:
		for gi in mod.get("_mios"):
			if is_instance_valid(gi) and gi.visible:
				n += 1
	return n

## (29) Un toque a mano: arma por la ÓRBITA y toca con el COMETA. ¿Ha tocado?
func _tocar_en_escena() -> bool:
	var armo: bool = await _armar()
	if not armo:
		return false
	var t0: int = inst._reglas.toques
	inst._al_salir(Vector2.ZERO, int(_idx["cometa"]))
	return inst._reglas.toques == t0 + 1

## (29) Las grabaciones nuevas desde `antes`: cuántos renglones `n_oferta` y `n_mejora`.
func _renglones_mejoras(antes: PackedStringArray) -> Array:
	var of := 0
	var me := 0
	var n := 0
	for f in _csvs():
		if f in antes:
			continue
		n += 1
		var filas: Array[PackedStringArray] = _leer_csv(f)["filas"]
		of += _cuenta(filas, "n_oferta")
		me += _cuenta(filas, "n_mejora")
	return [n, of, me]

## (29) Apaga la vela y espera al cartel del final (sin depender del sonido).
func _apagar_hasta_el_cartel() -> bool:
	inst._reglas.apagar_ya()
	for _i in 300:
		await _cuadro()
		if inst._estado == Prueba.Estado.FIN and inst._fin_cartel:
			await _cuadros(3)
			return true
	return false

## (29) LAS MEJORAS EN LA ESCENA DE VERDAD. Noche 1, encendidas: el primer toque abre la
## oferta y se ve; el CORO coge la de los braseros; con una oferta abierta se apaga la
## vela: con el cartel del final no queda ningún sitio encendido ni nada en cola, y la
## grabación lleva `n_oferta` y `n_mejora`. Noche 2, encendidas otra vez: no hereda nada;
## con una oferta abierta, la pausa la deja y ESC (dejar la noche) la apaga. Noche 3,
## apagadas en la misma escena: ni mejoras, ni una luz, ni un renglón nuevo.
func _mejoras_en_la_escena() -> void:
	var antes_1 := _csvs()
	var juega := await _noche_bien({"mejoras.encendidas": "true"})
	var m = inst._reglas.mejoras
	_ok(juega and m != null, "(29) con encendidas = true se empieza una noche con mejoras: %s" % _foto_cartel())
	if not juega or m == null:
		await _a_la_portada()
		return
	await _cuadros(5)
	var luces_0 := _luces_mejoras(false)
	var toco := await _tocar_en_escena()
	await _cuadros(5)
	var sitios_1 := _luces_mejoras(true)
	_ok(toco and m.encendidos.size() == 3 and sitios_1 > 0 and luces_0 <= 0,
		"(29) el primer toque abre la oferta de tres sitios y se ven (antes %d luces; después %d sitios encendidos; %s)" % [
		luces_0, sitios_1, str(m.encendidos)])
	inst._al_salir(Vector2.ZERO, int(_idx["estacion"]))
	await _cuadros(3)
	_ok(m.cogidas == ["braseros"], "(29) completar el CORO con su sitio encendido coge la de los braseros: %s" % str(m.cogidas))
	if m.encendidos.is_empty():
		# Otra oferta: un toque que cumple hora (con BASE, una hora son 120 de repique).
		inst._reglas.repique += 200.0
		await _tocar_en_escena()
	await _cuadros(5)
	var abierta: int = m.encendidos.size()
	var sitios_2 := _luces_mejoras(true)
	var cartel := await _apagar_hasta_el_cartel()
	var sitios_fin := _luces_mejoras(true)
	_ok(abierta > 0 and sitios_2 > 0 and cartel and m.encendidos.is_empty() and m.ofertas_en_cola == 0 and sitios_fin == 0,
		"(29) la vela que se apaga con una oferta abierta (%d sitios, %d luces): con el cartel del final (%s) no queda sitio encendido (%s, %d luces) ni cola (%d)" % [
		abierta, sitios_2, cartel, str(m.encendidos), sitios_fin, m.ofertas_en_cola])
	await _a_la_portada()
	var r1 := _renglones_mejoras(antes_1)
	_ok(r1[0] == 1 and r1[1] >= 1 and r1[2] == 1,
		"(29) la grabación de la noche encendida lleva renglones n_oferta y n_mejora (grabaciones %d, n_oferta %d, n_mejora %d)" % r1)
	# Noche 2: otra noche seguida, encendidas.
	var antes_2 := _csvs()
	juega = await _noche_bien({"mejoras.encendidas": "true"})
	m = inst._reglas.mejoras
	await _cuadros(5)
	_ok(juega and m != null and m.cogidas.is_empty() and m.encendidos.is_empty() and m.racha_braseros == 0
		and m.tumbadas == [0, 0, 0] and m.velas_dadas == 0 and m.ofertas_en_cola == 0 and _luces_mejoras(false) == 0,
		"(29) otra noche seguida no hereda nada: ni mejoras, ni oferta, ni cola, ni cuentas, ni una luz (%s; %d luces)" % [
		"sin mejoras" if m == null else "cogidas %s encendidos %s racha %d tumbadas %s velas %d cola %d" % [
		str(m.cogidas), str(m.encendidos), m.racha_braseros, str(m.tumbadas), m.velas_dadas, m.ofertas_en_cola],
		_luces_mejoras(false)])
	if not juega or m == null:
		await _a_la_portada()
		return
	await _tocar_en_escena()
	await _pulsar(KEY_P)
	await _cuadros(5)
	var en_pausa: int = m.encendidos.size()
	var luces_pausa := _luces_mejoras(true)
	await _pulsar(KEY_ESCAPE)
	await _cuadros(5)
	var sitios_dejada := _luces_mejoras(true)
	_ok(en_pausa == 3 and luces_pausa > 0 and m.encendidos.is_empty() and m.ofertas_en_cola == 0 and sitios_dejada == 0,
		"(29) la pausa deja la oferta encendida (%d sitios, %d luces) y dejar la noche (ESC) la apaga (%s, %d luces, cola %d; estado %s)" % [
		en_pausa, luces_pausa, str(m.encendidos), sitios_dejada, m.ofertas_en_cola, str(inst._estado)])
	await _a_la_portada()
	var r2 := _renglones_mejoras(antes_2)
	_ok(r2[0] == 1 and r2[1] >= 1, "(29) la noche dejada también apunta su oferta (grabaciones %d, n_oferta %d, n_mejora %d)" % r2)
	# Noche 3: apagadas, en la misma escena.
	var antes_3 := _csvs()
	juega = await _noche_bien({})
	_ok(juega and inst._reglas.mejoras == null, "(29) de encendidas a apagadas entre dos noches: la siguiente no tiene mejoras (%s)" % str(inst._reglas.mejoras))
	if juega:
		await _tocar_en_escena()
		_golpe_a_mano_estacion()
		await _cuadros(10)
		var luces_3 := _luces_mejoras(false)
		await _apagar_hasta_el_cartel()
		_ok(luces_3 == 0 and _luces_mejoras(false) == 0,
			"(29) apagadas, después de una noche encendida: ni una luz de las mejoras, jugando (%d) ni con el cartel (%d)" % [
			luces_3, _luces_mejoras(false)])
	await _a_la_portada()
	var r3 := _renglones_mejoras(antes_3)
	_ok(r3[0] == 1 and r3[1] == 0 and r3[2] == 0,
		"(29) la grabación de la noche apagada no lleva ningún renglón de mejoras (grabaciones %d, n_oferta %d, n_mejora %d)" % r3)

## (29) Completa el CORO a mano (con mejoras, cogería; apagadas, solo paga).
func _golpe_a_mano_estacion() -> void:
	inst._al_salir(Vector2.ZERO, int(_idx["estacion"]))

## (28) Apaga la vela y espera al cartel del final. Devuelve [cartel visto, fotogramas del
## fin a oscuras (sin cartel) con el aire fundiéndose, dos fotogramas después del cartel: el
## aire suena, el aire se está fundiendo; y 1,2 s después: el aire suena, se está fundiendo].
func _hasta_el_cartel() -> Array:
	var son: SonidoNoche = inst._son
	inst._reglas.apagar_ya()
	var visto := false
	var a_oscuras_fundiendo := 0
	for _i in 300:
		await _cuadro()
		if inst._estado == Prueba.Estado.FIN and inst._fin_cartel:
			visto = true
			break
		if son.aire_fundiendo():
			a_oscuras_fundiendo += 1
	await _cuadros(2)
	var suena_al_salir := son.bucle_suena("aire_sala_bucle")
	var fundiendo_al_salir := son.aire_fundiendo()
	await _segundos(1.2)
	return [visto, a_oscuras_fundiendo, suena_al_salir, fundiendo_al_salir,
		son.bucle_suena("aire_sala_bucle"), son.aire_fundiendo()]

func _ultimo_parrafo() -> String:
	var p := _parrafos()
	return p[p.size() - 1] if p.size() > 0 else ""

## (21) ¿Se ha quedado en el cartel de fin, con las teclas admitidas?
func _sigue_en_el_fin() -> bool:
	return inst._estado == Prueba.Estado.FIN and inst._vista.hay_cartel() and inst._fin_cartel \
		and not inst._fin_corre and inst._vista._titulo in TITULOS_FIN

## (21) Vuelve a la portada con las teclas de quien juega, esté donde esté (jugando,
## en la pausa o en un cartel de fin): así la grabación queda cerrada. Sirve también
## cuando la escena no hace lo que se espera, para que lo de abajo no lo pague.
func _a_la_portada() -> void:
	for _i in 600:
		if inst._estado == Prueba.Estado.QUIEN:
			return
		if _jugando():
			await _pulsar(KEY_P)
		elif inst._estado == Prueba.Estado.PAUSA or (inst._estado == Prueba.Estado.FIN and not inst._fin_corre):
			await _pulsar(KEY_ESCAPE)
		else:
			await _cuadro()
			continue
		await _cuadros(2)

# -------------------------------------------------------------------- la sonda

func _correr() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--numeros="):
			_ruta_cfg = arg.trim_prefix("--numeros=")
		elif arg.begins_with("--registro="):
			_registro = arg.trim_prefix("--registro=")
		elif arg.begins_with("--mis-capturas="):
			_capturas = arg.trim_prefix("--mis-capturas=")
		elif arg.begins_with("--sustituir="):
			_sustituto = arg.trim_prefix("--sustituir=")
	# Un `--sustituir=` que no se sabe usar (el formato de las otras sondas, `res://…=RUTA`, o
	# una copia que no existe) para en rojo: no se juega con la escena de verdad creyendo que
	# es la copia rota.
	if _sustituto != "" and (_sustituto.contains("=") or not FileAccess.file_exists(_sustituto)):
		print("FALLO: no sé qué sustituir: «%s» (aquí va --sustituir=RUTA de un guion que exista y herede de una_noche.gd)" % _sustituto)
		print("sonda_una_noche: 1 comprobaciones, 1 fallos")
		quit(1)
		return
	var reg := _registro.replace("\\", "/")
	if _ruta_cfg == "" or not reg.begins_with(SOLO_AQUI) or not _ruta_cfg.replace("\\", "/").begins_with(SOLO_AQUI):
		print("sonda_una_noche: hacen falta --numeros= y --registro= dentro de %s" % SOLO_AQUI)
		print("sonda_una_noche: 0 comprobaciones, 1 fallos")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(_registro)
	DirAccess.make_dir_recursive_absolute(_capturas)
	for f in _csvs():
		DirAccess.remove_absolute(f)
	# (15) La vela se mira en cada fotograma que se dibuja, toda la sonda.
	RenderingServer.frame_pre_draw.connect(_al_dibujar)

	# --- (11) el .bat no se queda esperando al juego
	var bat := FileAccess.get_file_as_string(BAT)
	_ok(bat != "" and bat.find("/wait") < 0, "(11) JUGAR_UNA_NOCHE.bat abre el juego sin /wait")
	_ok(bat.find("No encuentro Godot") >= 0, "(11) el .bat sigue diciendo si no encuentra Godot")
	# VER_EL_ALBA.bat: existe, abre la escena de la demo, le pasa `--numeros=` con la COPIA
	# (no el fichero de verdad), no se queda esperando al juego y la copia que saca lleva el
	# alba en la primera hora. Se ensaya su cambio con el numeros.cfg de hoy.
	var alba_bat := FileAccess.get_file_as_string(BAT_ALBA)
	_ok(alba_bat != "", "(11) VER_EL_ALBA.bat existe y se puede leer")
	_ok(alba_bat.find("res://cripta3d/una_noche/una_noche.tscn") >= 0,
		"(11) VER_EL_ALBA.bat abre la escena de la demo (una_noche.tscn)")
	_ok(alba_bat.find("\"--numeros=%ALBA_COPIA%\"") >= 0 and alba_bat.find("set \"ALBA_COPIA=%TEMP%") >= 0,
		"(11) VER_EL_ALBA.bat le pasa --numeros= con la copia de la carpeta temporal")
	_ok(alba_bat.find("--numeros=%ALBA_ORIGINAL%") < 0 and alba_bat.find("WriteAllText($env:ALBA_ORIGINAL") < 0,
		"(11) VER_EL_ALBA.bat no escribe ni apunta el juego al numeros.cfg de verdad")
	_ok(alba_bat.find("/wait") < 0 and alba_bat.find("No encuentro Godot") >= 0 and alba_bat.find("horas_alba = 1") >= 0,
		"(11) VER_EL_ALBA.bat no espera al juego, dice si no encuentra Godot y pone horas_alba = 1")
	# La copia se llama como la que el juego reconoce para cambiar el pie del error.
	_ok(alba_bat.find("\\" + UnaNoche.COPIA_DEL_ALBA + "\"") >= 0,
		"(11) VER_EL_ALBA.bat saca la copia con el nombre que reconoce el juego («%s»)" % UnaNoche.COPIA_DEL_ALBA)
	# Lo que se ensaya abajo es LA MISMA expresión que lleva el .bat, tal cual.
	_ok(alba_bat.find("'" + EXPR_ALBA + "'") >= 0,
		"(11) VER_EL_ALBA.bat cambia la línea con la expresión que ensaya la sonda: %s" % EXPR_ALBA)
	var real_txt := FileAccess.get_file_as_string(NUMEROS_REAL)
	var cambio := RegEx.create_from_string(EXPR_ALBA)
	_ok(cambio.search_all(real_txt).size() == 1,
		"(11) numeros.cfg tiene UNA línea que empieza por horas_alba (la que cambia el .bat): %d" % cambio.search_all(real_txt).size())
	var copia_alba := cambio.sub(real_txt, "horas_alba = 1", true)
	var ruta_copia := SOLO_AQUI.path_join("numeros_alba_de_prueba.cfg")
	var fc := FileAccess.open(ruta_copia, FileAccess.WRITE)
	fc.store_string(copia_alba)
	fc.close()
	var n_alba := Numeros.new()
	var copia_bien := n_alba.leer(ruta_copia)
	_ok(copia_bien and int(n_alba.dame("horas", "horas_alba", 0)) == 1 and copia_alba != real_txt,
		"(11) la copia que saca VER_EL_ALBA.bat se lee bien y lleva horas_alba = 1 (error «%s»)" % n_alba.error)
	# Otra pasada con la línea sangrada (espacios y un tabulador delante), que el juego
	# acepta: el .bat la cambia igual, y en la copia queda pegada al margen.
	var sangrado := real_txt.replace("\nhoras_alba", "\n \t horas_alba")
	_ok(sangrado != real_txt and cambio.search_all(sangrado).size() == 1,
		"(11) con la línea de horas_alba sangrada, la expresión del .bat la encuentra (una vez): %d" % cambio.search_all(sangrado).size())
	var copia_sangrada := cambio.sub(sangrado, "horas_alba = 1", true)
	fc = FileAccess.open(ruta_copia, FileAccess.WRITE)
	fc.store_string(copia_sangrada)
	fc.close()
	var n_sangrada := Numeros.new()
	var sangrada_bien := n_sangrada.leer(ruta_copia)
	_ok(sangrada_bien and int(n_sangrada.dame("horas", "horas_alba", 0)) == 1 and copia_sangrada.find("\nhoras_alba = 1") >= 0,
		"(11) con la línea sangrada, la copia se lee bien y lleva horas_alba = 1 al margen (error «%s»)" % n_sangrada.error)
	DirAccess.remove_absolute(ruta_copia)

	# --- (b) con el fichero de números roto
	_escribir_cfg({}, "vela.baja")
	if _sustituto == "":
		inst = (load(ESCENA) as PackedScene).instantiate() as UnaNoche
	else:
		# La escena es solo el nodo con su guion: con la copia rota, lo mismo a mano.
		var rota := load(_sustituto) as GDScript
		inst = (rota.new() as UnaNoche) if rota != null else null
		_ok(inst != null, "(sustituir) la copia rota %s carga y hereda de una_noche.gd" % _sustituto)
		if inst == null:
			print("sonda_una_noche: %d comprobaciones, %d fallos" % [_n, _fallos])
			quit(1)
			return
		inst.name = "UnaNoche"
		print("sonda_una_noche: juega con %s" % _sustituto)
	root.add_child(inst)
	for _i in 3600:
		if not inst._cargando:
			break
		await _cuadro()
	await _cuadros(10)
	_dato("carga de la escena: %d fotogramas" % _cuadro_n)
	for r in inst.mesa.rampas.size():
		_idx[inst.mesa.rampas[r].nombre] = r
	_ok(root.title == "Cascabel 3D · UNA NOCHE", "(a) título de la ventana: «%s»" % root.title)
	_ok(inst._estado == Prueba.Estado.QUIEN, "(b) con el cfg roto, la escena abre en la portada")
	_ok(inst._vista.hay_cartel() and inst._vista._titulo == "UNA NOCHE", "(b) cartel de portada")
	_ok(_hay_parrafo("No se puede jugar"), "(b) la portada dice que no se puede jugar: %s" % str(_parrafos()))
	_ok(_hay_parrafo("«baja» en [vela]"), "(b) la portada dice qué falla («baja» en [vela]): %s" % str(_parrafos()))
	_ok(inst._vista._pie == PIE_ERROR, "(8) pie del cartel roto: «%s»" % inst._vista._pie)
	_ok(_veces_en_cartel(inst._error_cfg) == 1, "(8) el error sale UNA vez en la portada (%d)" % _veces_en_cartel(inst._error_cfg))
	# (b2) Y no espera: sin números buenos no hay nada que empezar. Se mira aquí, antes
	# de la primera D, porque esa D gastaría una espera puesta al abrir (la carga dura
	# más que la espera) y después ya no se vería.
	_ok(inst._espera_en == -1,
		"(21)(b2) al abrir con el fichero mal, la portada no tiene espera puesta: se esperaba _espera_en -1 y salió %d" % inst._espera_en)
	await _pulsar(KEY_D)
	await _cuadros(5)
	_ok(inst._estado == Prueba.Estado.QUIEN, "(b) con el cfg roto, la D no empieza la noche")
	_ok(_csvs().is_empty(), "(b) con el cfg roto no se abre grabación")

	# --- (b2) y (k3), del (21): EL JUEGO SE ABRIÓ CON EL FICHERO MAL. (b2) La portada
	# sin números buenos no espera (no hay nada que empezar): arreglado el fichero, la
	# D del fotograma siguiente empieza, sin pasar por `_ir_a_quien`. (k3) Con esa
	# noche en marcha (empezada con el fichero BIEN) se vuelve a escribir la MISMA
	# errata de la apertura y se deja la noche desde la pausa: la portada lo enseña
	# ahora en su párrafo de «se juega con los últimos buenos», y la D del fotograma
	# siguiente se traga. Que la portada de «No se puede jugar» lo enseñara no lo deja
	# leído: desde entonces el fichero se leyó bien, y el error que vuelve es nuevo.
	# Sus grabaciones se borran al acabar: lo de abajo empieza sin ninguna.
	var err_b: String = inst._error_cfg
	_ok(inst._espera_en == -1,
		"(21)(b2) la portada sin números buenos no tiene espera puesta: se esperaba _espera_en -1 y salió %d" % inst._espera_en)
	_escribir_cfg()
	var en_b2 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_b2 > 0 and inst._persona == "DANIEL" and is_equal_approx(inst._reglas.vela, 150.0) and inst._error_cfg == "",
		"(21)(b2) abierto con el fichero mal, arreglado y la D al fotograma siguiente: se esperaba JUGANDO en 2 fotogramas como DANIEL, con la vela a 150 y sin error, y salió en %d fotogramas, %s, vela %.1f, error «%s», %s" % [
		en_b2, inst._persona, inst._reglas.vela, inst._error_cfg, _foto_cartel()])
	await _pulsar(KEY_ESCAPE)
	var pausa_k3 := inst._estado == Prueba.Estado.PAUSA
	_escribir_cfg({}, "vela.baja")
	var n_k3 := _csvs().size()
	await _pulsar(KEY_ESCAPE)
	_ok(en_b2 > 0 and pausa_k3 and _portada_con(err_b),
		"(21)(k3) jugando con el fichero arreglado, ESC (la pausa: %s), la misma errata de la apertura y ESC: se esperaba la portada con «%s» una vez, en su párrafo de «%s», y el pie «%s», y salió %s" % [
		str(pausa_k3), err_b, SE_JUEGA_CON_BUENOS, UnaNoche.PIE_ERROR, _foto_cartel()])
	await _pulsar(KEY_D)
	await _cuadros(2)
	_ok(_portada_con(err_b) and _csvs().size() == n_k3,
		"(21)(k3) la misma errata de la apertura, otra vez, y la D en el fotograma siguiente: se esperaba que se tragara (la portada igual, con el error una vez y su pie, y %d .csv), y salió %s, %d .csv" % [
		n_k3, _foto_cartel(), _csvs().size()])
	await _pasar_la_espera()
	var en_k3 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_k3 > 0 and inst._persona == "DANIEL" and is_equal_approx(inst._reglas.vela, 150.0) and _csvs().size() == n_k3 + 1,
		"(21)(k3) pasada la espera sin pulsar, la D: se esperaba JUGANDO en 2 fotogramas como DANIEL, con la vela a 150 (la de los últimos buenos) y un .csv nuevo (%d), y salió en %d fotogramas, %s, vela %.1f, %d .csv" % [
		n_k3 + 1, en_k3, inst._persona, inst._reglas.vela, _csvs().size()])
	await _a_la_portada()
	for f in _csvs():
		DirAccess.remove_absolute(f)
	_ok(_csvs().is_empty(), "(21)(k3) las grabaciones del (b2) y el (k3) se han borrado: quedan %s" % str(_csvs()))

	# --- (a) la portada, con números buenos
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(30)
	await _capturar("portada")
	_ok(inst._estado == Prueba.Estado.QUIEN and inst._vista.hay_cartel(), "(a) portada con cartel")
	# El texto de VERDAD (portada.txt): solo su forma, no sus palabras (se puede cambiar
	# sin que esto se ponga rojo). Que se lee, que la hora se ha cambiado y que ni el
	# párrafo de antes ni el de «si cumples la…» salen.
	var par_real := _parrafos().duplicate()
	_ok(inst._ruta_portada == UnaNoche.RUTA_PORTADA and FileAccess.file_exists(UnaNoche.RUTA_PORTADA),
		"(a) sin --portada=, la portada lee portada.txt (%s)" % inst._ruta_portada)
	_ok(par_real.size() > 0 and par_real[0].strip_edges() != "" and not _hay_parrafo("{hora}")
		and not par_real[0].begins_with(";") and not _hay_parrafo("Si cumples la") and not _hay_parrafo("Que no se apague la vela."),
		"(a) la portada de verdad abre con el texto de portada.txt, con la hora ya cambiada y sin lo de antes: %s" % str(par_real))
	_dato("(a) la portada de verdad dice: %s" % str(par_real))
	# Desde aquí, el texto de la sonda en su fichero: lo primero que se lee es lo suyo, en
	# su orden, con {hora} cambiada por «tercera» (BASE: horas_alba = 3), y sin notas.
	var par := await _portada_con_texto("; una nota\n\n" + P_SONDA_1 + "\r\n   \n; otra nota\n" + P_SONDA_2_BRUTO + "\n")
	await _capturar("portada_de_la_sonda")
	_ok(par.size() > 2 and par[0] == P_SONDA_1 and par[1] == P_SONDA_2,
		"(a) lo primero de la portada es el texto del fichero, en su orden y con la hora cambiada: %s" % str(par))
	_ok(not _hay_parrafo("Que no se apague la vela.") and not _hay_parrafo("Si cumples la") and not _hay_parrafo("{hora}"),
		"(a) ni el párrafo de antes ni el de «si cumples la…» ni {hora} sin cambiar: %s" % str(par))
	par = await _portada_con_texto("\uFEFF" + P_SONDA_1)
	_ok(par.size() > 0 and par[0] == P_SONDA_1, "(a) una marca de orden de bytes al principio del fichero no se cuela en el texto: «%s»" % (par[0] if par.size() > 0 else ""))
	# Los casos que acaban en la frase de serie: sin fichero, vacío y solo notas.
	var serie := PORTADA_SERIE % "tercera"
	inst._ruta_portada = PORTADA_NO_EXISTE
	inst._ir_a_quien()
	await _cuadros(3)
	await _capturar("portada_de_serie")
	var par_serie := _parrafos().duplicate()
	_ok(par_serie.size() > 0 and par_serie[0] == serie,
		"(a) con un --portada= que no existe sale la frase de serie, con la hora cambiada: «%s»" % (par_serie[0] if par_serie.size() > 0 else ""))
	var alto_serie := _alto_del_cartel()
	_dato("(a) la portada de serie mide %.0f px de alto en un lienzo de %s" % [alto_serie, str(inst._vista.size)])
	_ok(alto_serie <= minf(inst._vista.size.y, 1080.0) - 12.0,
		"(a) la portada de serie cabe entera en 1920x1080 (mide %.0f px, con 12 de margen sobre %.0f)" % [alto_serie, minf(inst._vista.size.y, 1080.0)])
	par = await _portada_con_texto("")
	_ok(par.size() > 0 and par[0] == serie, "(a) un fichero vacío cae en la frase de serie: «%s»" % (par[0] if par.size() > 0 else ""))
	par = await _portada_con_texto("; solo notas\n; y más notas\n")
	_ok(par.size() > 0 and par[0] == serie, "(a) un fichero de solo notas cae en la frase de serie: «%s»" % (par[0] if par.size() > 0 else ""))
	# Como mucho tres líneas, y una línea larguísima se recorta con «…».
	par = await _portada_con_texto("uno\ndos\ntres\ncuatro\ncinco\n")
	_ok(par.size() > 2 and par[0] == "uno" and par[1] == "dos" and par[2] == "tres" and not _hay_parrafo("cuatro"),
		"(a) como mucho tres líneas del fichero: %s" % str(par))
	par = await _portada_con_texto("palabra ".repeat(60).strip_edges())
	_ok(par.size() > 0 and par[0].length() <= UnaNoche.PORTADA_LETRAS and par[0].ends_with("…"),
		"(a) una línea larguísima se recorta a %d letras con «…»: %d letras, acaba en «%s»" % [
		UnaNoche.PORTADA_LETRAS, par[0].length() if par.size() > 0 else -1, par[0].right(3) if par.size() > 0 else ""])
	# El peor caso: tres líneas de las más largas que dejan pasar. Tiene que caber entero.
	var larga := "campanada ".repeat(30).substr(0, UnaNoche.PORTADA_LETRAS - 1).strip_edges()
	par = await _portada_con_texto(larga + "\n" + larga + "\n" + larga + "\n")
	await _capturar("portada_tres_largas")
	var alto_3 := _alto_del_cartel()
	_dato("(a) la portada con tres líneas de %d letras mide %.0f px de alto" % [larga.length(), alto_3])
	_ok(par.size() > 2 and alto_3 <= minf(inst._vista.size.y, 1080.0) - 12.0,
		"(a) el peor caso (tres líneas largas) cabe entero en 1920x1080: %d párrafos, %.0f px" % [par.size(), alto_3])
	DirAccess.remove_absolute(PORTADA_SONDA)
	# --portada=RUTA: lo que vale cada forma de pasarla.
	_ok(inst._ruta_portada_de(PackedStringArray(["--numeros=C:/x/n.cfg", "--registro=C:/x"])) == UnaNoche.RUTA_PORTADA
		and inst._ruta_portada_de(PackedStringArray(["--numeros=C:/x/n.cfg", "--portada=C:/x/otra.txt"])) == "C:/x/otra.txt"
		and inst._ruta_portada_de(PackedStringArray(["--portada="])) == UnaNoche.RUTA_PORTADA,
		"(a) --portada=RUTA cambia el fichero de la portada; sin ella, o vacía, vale portada.txt")
	# Y se vuelve al de verdad para el resto de la sonda.
	inst._ruta_portada = UnaNoche.RUTA_PORTADA
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(30)
	_ok(_hay_parrafo(UnaNoche.INSTRUCCIONES), "(a) la portada lleva las instrucciones")
	_ok(not _hay_parrafo("error"), "(a) con números buenos la portada no habla de errores")
	_ok(_opcion("D") == "DANIEL" and _opcion("F") == "FÁTIMA", "(a) opciones D y F: %s" % str(inst._vista._opciones))
	_ok(_opcion("O") == "INVITADO (OTRA PERSONA)", "(8) la O dice «INVITADO (OTRA PERSONA)»: «%s»" % _opcion("O"))
	_ok(_opcion("ENTER") == "JUGAR COMO DANIEL", "(a) ENTER sin nadie grabado: «%s»" % _opcion("ENTER"))
	_ok(inst.sonido is SonidoNoche and inst.sonido == inst._son, "(a) el sonido es el de la noche")
	_ok(inst._son.mudo, "(a) en la portada el sonido está mudo")
	_ok(inst.piloto, "(a) en la portada la mesa juega sola")
	_ok(not inst._reglas.encendida, "(a) en la portada el candelero está apagado")
	_ok(not bool(inst.marcador.con_sello) and not bool(inst.marcador.con_teclas),
		"(1) el sello y las teclas de al empezar no se pintan (con_sello %s, con_teclas %s)" % [
		str(inst.marcador.con_sello), str(inst.marcador.con_teclas)])
	var pos0: Vector2 = inst.mesa.bola_en_peligro().pos
	var movida := false
	var con_sonido := 0
	for _i in 120:
		await _cuadro()
		if inst.mesa.bola_en_peligro().pos.distance_to(pos0) > 20.0:
			movida = true
		if not _suenan().is_empty():
			con_sonido += 1
	_ok(movida, "(a) la mesa se mueve sola detrás de la portada")
	_ok(con_sonido == 0, "(a) en la portada no suena nada: %d fotogramas con algún reproductor sonando" % con_sonido)

	# --- (8) con un error y los últimos números buenos: el error, una vez
	_escribir_cfg({}, "vela.baja")
	inst._ir_a_quien()
	await _cuadros(30)
	await _capturar("portada_error")
	_ok(_hay_parrafo("se juega con los últimos buenos"), "(8) con números buenos de antes, la portada lo dice: %s" % str(_parrafos()))
	_ok(inst._vista._pie == PIE_ERROR, "(8) pie con el error: «%s»" % inst._vista._pie)
	_ok(_veces_en_cartel(inst._error_cfg) == 1, "(8) el error sale UNA vez (%d)" % _veces_en_cartel(inst._error_cfg))
	# Con la copia de VER_EL_ALBA.bat, el pie dice lo que sí funciona (cerrar y volver a
	# abrir el acceso). Solo se cambia el nombre del fichero que lee, y se deja como estaba.
	var ruta_8: String = inst._ruta_numeros
	inst._ruta_numeros = "C:\\Temp\\" + UnaNoche.COPIA_DEL_ALBA
	inst._mostrar_portada()
	await _cuadros(5)
	await _capturar("portada_error_copia_del_alba")
	var pie_copia: String = inst._vista._pie
	inst._ruta_numeros = ruta_8
	inst._mostrar_portada()
	await _cuadros(2)
	_ok(pie_copia == PIE_ERROR_COPIA and inst._vista._pie == PIE_ERROR,
		"(8) con la copia del alba el pie manda cerrar y volver a abrir el acceso: «%s»; con el de la sonda, «%s»" % [pie_copia, inst._vista._pie])
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(30)

	# --- (c) la D empieza la noche, con la cámara en la nave
	_camara_arriba()
	_tecla(KEY_D, true)
	var en := -1
	for i in 2:
		await _cuadro()
		if _jugando() and _en_carril() and not inst._vista.hay_cartel() and not inst._son.mudo:
			en = i + 1
			break
	_tecla(KEY_D, false)
	_ok(en > 0, "(c) D → JUGANDO, bola en el carril, sin cartel y con sonido, en 2 fotogramas (estado %d, carril %s, cartel %s, mudo %s)" % [
		inst._estado, str(_en_carril()), str(inst._vista.hay_cartel()), str(inst._son.mudo)])
	_dato("(c) de la D a jugar: %d fotogramas" % en)
	var alta_ini: float = inst._camara_grande.alta
	_ok(alta_ini < 0.05 and inst._camara_grande.objetivo <= 0.0,
		"(2) la noche empieza con la cámara en la nave (alta %.3f, objetivo %.3f)" % [alta_ini, inst._camara_grande.objetivo])
	_ok(inst._persona == "DANIEL", "(c) juega DANIEL")
	_ok(not inst._reglas.encendida, "(c) la noche empieza con la vela apagada")
	var ruta1 := inst._grab.ruta
	await _cuadros(20)
	_dato("(2) a los 20 fotogramas: alta %.3f, cam_t %.3f, cam_x %.3f" % [inst._camara_grande.alta, inst._cam_t, inst._cam_x])
	_ok(inst._camara_grande.alta < 0.05, "(2) y sigue en la nave con la bola en el carril (alta %.3f)" % inst._camara_grande.alta)
	await _capturar("noche_empieza")
	var avisos_noche1 := _avisos.size()

	# --- (19) la luz de la sala y el candelero, con una noche de mentira que solo
	# ve la sala (la de verdad sigue con la bola quieta en el carril). Los números
	# esperados van escritos arriba, en la sonda.
	var mn := inst._mundo_n
	var caja_saque := _caja_px()
	_ok(caja_saque.has_area() and _llama_dentro(), "(19) en el saque, el candelero tiene caja y la llama cae en la pantalla (caja %s, llama %s)" % [
		str(caja_saque), str(mn.llama_en_pantalla())])
	var mentira := Noche.new()
	mentira.vela_tope = 200.0
	mentira.horas_alba = inst._reglas.horas_alba
	mentira.animas_por_hora = 12.0
	mentira.vela = 150.0
	var umbral_antes: float = mn.umbral_baja
	mn.umbral_baja = 20.0
	mn.noche = mentira
	var luces := {}
	await _segundos(2.0)
	luces["sin_encender"] = _luz_sala()
	mentira.encendida = true
	for paso: Array in [["v60", 60.0, 2.5], ["v35", 35.0, 2.0], ["v25", 25.0, 2.0], ["v20", 20.0, 2.0], ["v5", 5.0, 2.0]]:
		mentira.vela = float(paso[1])
		await _segundos(float(paso[2]))
		luces[paso[0]] = _luz_sala()
	var brillo_jugando: float = mn._candelero.get("brillo")
	mentira.alba = true
	mentira.vela = 60.0
	await _segundos(4.0)
	luces["alba_v60"] = _luz_sala()
	mentira.vela = 10.0
	await _segundos(2.0)
	luces["alba_v10"] = _luz_sala()
	mentira.terminada = true
	await _segundos(2.0)
	luces["apagada"] = _luz_sala()
	var brillo_apagado: float = mn._candelero.get("brillo")
	var luz_mal := PackedStringArray()
	for k: String in LUZ_ESPERADA:
		if absf(float(luces.get(k, -1.0)) - float(LUZ_ESPERADA[k])) > 0.003:
			luz_mal.append("%s %.4f (y es %.4f)" % [k, float(luces.get(k, -1.0)), float(LUZ_ESPERADA[k])])
	_dato("(19) la luz de la sala: %s" % str(luces))
	_ok(luz_mal.is_empty(), "(19) la sala avisa por grados, con el alba y apagada, a los números de siempre: %s" % ", ".join(luz_mal))
	_ok(absf(brillo_apagado - BRILLO_APAGADO_ESPERADO) < 0.002 and absf(brillo_jugando - 1.0) < 0.002,
		"(19) el candelero apagado luce menos: brillo %.3f apagado (y es %.1f), %.3f jugando (y es 1)" % [
		brillo_apagado, BRILLO_APAGADO_ESPERADO, brillo_jugando])
	# La caja no cambia con la vela: al 100 % y al 8 %.
	mentira.terminada = false
	mentira.alba = false
	mentira.vela = 200.0
	await _segundos(1.0)
	var caja_100 := _caja_px()
	mentira.vela = 16.0
	await _segundos(1.0)
	var caja_8 := _caja_px()
	_ok(_dif_cajas(caja_100, caja_8) <= 1.0 and _dif_cajas(caja_100, caja_saque) <= 1.0,
		"(19) la caja del candelero es la misma con la vela al 100 %% y al 8 %% (%s, %s, se separan %.2f px)" % [
		str(caja_100), str(caja_8), _dif_cajas(caja_100, caja_8)])
	# Y en el ÁBSIDE (la cámara de juego arriba, como la deja la mesa sola).
	_camara_arriba()
	await _segundos(1.5)
	var caja_abside := _caja_px()
	_ok(inst._camara_grande.alta > 0.95 and _dif_cajas(caja_abside, caja_saque) <= 1.0 and _llama_dentro(),
		"(19) en el ÁBSIDE (alta %.2f), la misma caja que en el saque y la llama en la pantalla (%s, se separan %.2f px, llama %s)" % [
		inst._camara_grande.alta, str(caja_abside), _dif_cajas(caja_abside, caja_saque), str(mn.llama_en_pantalla())])
	inst._camara_grande.alta = 0.0
	inst._camara_grande.objetivo = 0.0
	inst._cam_t = 1.0
	inst._cam_x = 0.0
	# La campanilla se inclina con la carga: nada vacía, la mitad a media carga, del
	# todo llena y armada (sin el temblor ni la vuelta, que van aparte).
	var inclinas := {}
	for paso: Array in [["vacia", 0.0, false], ["media", 0.5, false], ["llena", 1.0, false], ["armada", 1.0, true]]:
		mentira.carga = float(paso[1])
		mentira.armada = bool(paso[2])
		await _segundos(1.5)
		inclinas[paso[0]] = float(mn._candelero.get("_inclina"))
	_dato("(19) la campanilla: %s" % str(inclinas))
	_ok(absf(float(inclinas["vacia"])) < 0.05 and absf(float(inclinas["media"]) - INCLINA_MAX_ESPERADA * 0.5) < 0.05
		and absf(float(inclinas["llena"]) - INCLINA_MAX_ESPERADA) < 0.05 and absf(float(inclinas["armada"]) - INCLINA_MAX_ESPERADA) < 0.05,
		"(19) la campanilla se inclina con la carga: 0, %.1f y %.1f grados (y son %s)" % [
		INCLINA_MAX_ESPERADA * 0.5, INCLINA_MAX_ESPERADA, str(inclinas)])
	mentira.carga = 0.0
	mentira.armada = false
	# Las velitas: tantas encendidas como horas cumplidas; la del alba no está hasta
	# la hora de antes, entonces está apagada, y luce al amanecer.
	var ha := mentira.horas_alba
	var velitas := PackedStringArray()
	var velitas_mal := PackedStringArray()
	for h in ha + 1:
		mentira.horas_cumplidas = h
		mentira.alba = h >= ha
		await _cuadros(3)
		var v := _velitas()
		var debe := [mini(h, ha - 1), h >= ha - 1, h >= ha]
		velitas.append("%d horas: %s" % [h, str(v)])
		if v != debe:
			velitas_mal.append("con %d horas %s y tocaba %s" % [h, str(v), str(debe)])
	_dato("(19) las velitas (encendidas, se ve la del alba, luce la del alba): %s" % " · ".join(velitas))
	_ok(velitas_mal.is_empty(), "(19) las velitas cuentan las horas y la del alba sale a su hora: %s" % ", ".join(velitas_mal))
	# La noche de verdad, otra vez.
	mn.noche = inst._noche
	mn.umbral_baja = umbral_antes
	mn.reiniciar_noche()
	await _cuadros(5)

	# --- (9) la ayuda y las teclas de mirar
	var teclas: Array = inst.marcador.teclas_ayuda
	_ok(_tiene_tecla(teclas, "P o ESC", "PAUSA") and _tiene_tecla(teclas, "ALT + F4", "SALIR")
		and _tiene_tecla(teclas, "H", "AYUDA") and _tiene_tecla(teclas, "C", "CÁMARA"),
		"(9) teclas de la ayuda: %s" % str(teclas))
	_ok(not bool(inst.marcador.con_cuentas), "(9) la ayuda va sin el bloque de CUENTAS")
	await _pulsar(KEY_H)
	await _cuadros(15)
	await _capturar("ayuda")
	await _pulsar(KEY_H)
	inst._camara_grande.fija = false
	inst.vista = 4
	await _pulsar(KEY_C)
	await _cuadros(1)
	var tras_plaza: String = inst.VISTAS[inst.vista]
	var fija1: bool = inst._camara_grande.fija
	_dato("(9) C desde PLAZA: %s, ábside fija %s" % [tras_plaza, str(fija1)])
	_ok(not (tras_plaza == "CRIATURA" and not fija1), "(9) la C se salta la vista CRIATURA")
	await _pulsar(KEY_C)
	await _cuadros(1)
	_ok(inst.vista == 0 and not inst._camara_grande.fija, "(9) y la siguiente C vuelve a SEGUIMIENTO (vista %d, fija %s)" % [
		inst.vista, str(inst._camara_grande.fija)])
	var cc: int = inst.criatura_camara
	await _pulsar(KEY_X)
	await _cuadros(1)
	_ok(inst.criatura_camara == cc, "(9) la X no hace nada (%d → %d)" % [cc, inst.criatura_camara])

	# --- (12) vela_2d: la cinta, y UNO U OTRO: el panel plano o el candelero
	_ok(_candelero_se_ve(), "(12) con vela_2d = false el candelero se ve")
	inst._vela_2d = true
	await _cuadros(12)
	_ok(inst._vista._cinta_der == "P o ESC: PAUSA", "(12) con vela_2d la cinta dice «P o ESC: PAUSA»: «%s»" % inst._vista._cinta_der)
	_dato("(12) cinta con vela_2d: «%s» · «%s» · «%s»" % [inst._vista._cinta_izq, inst._vista._cinta_centro, inst._vista._cinta_der])
	# Lo que nace después (una gota, el jirón y las chispas) tampoco se ve.
	inst._mundo_n.gota()
	inst._mundo_n.derrame()
	inst._mundo_n.toque(10.0)
	await _cuadros(8)
	var l2d: Vector2 = inst._mundo_n.llama_en_pantalla()
	var c2d: Rect2 = inst._mundo_n.candelero_en_pantalla()
	_ok(not _candelero_se_ve() and l2d == Vector2(-1.0, -1.0) and c2d == Rect2(),
		"(12) con vela_2d = true el candelero está oculto, también su gota, su jirón y sus chispas (se ve %s, llama %s, caja %s)" % [
		str(_candelero_se_ve()), str(l2d), str(c2d)])
	_ok(inst._vista.destellos_vela.x < 0.0, "(12) con vela_2d = true los destellos van a su sitio de siempre (%s)" % str(inst._vista.destellos_vela))
	await _capturar("vela_2d")
	inst._vela_2d = false
	await _cuadros(2)
	_ok(_candelero_se_ve() and inst._mundo_n.candelero_en_pantalla().has_area() and inst._mundo_n.llama_en_pantalla().x >= 0.0,
		"(12) con vela_2d = false el candelero vuelve, con su caja y su llama (se ve %s)" % str(_candelero_se_ve()))

	# --- (15) las seis vistas de la C: en RASANTE, CORO y PLAZA el candelero tapaba
	# la mesa, y ahí sale el panel plano; en las otras, el candelero. Uno u otro,
	# nunca los dos ni ninguno, y los destellos donde toca. Y la vuelta.
	inst._camara_grande.fija = false
	inst.vista = 0
	await _cuadros(3)
	var caja_vista0 := _caja_px()
	var recorrido := PackedStringArray()
	var vistas_mal := PackedStringArray()
	for i in 7:
		var nombre := _nombre_vista()
		var plano := _panel_plano()
		var cand := _candelero_se_ve()
		var quiere_plano: bool = nombre in VISTAS_PLANAS
		var que := "LOS DOS" if plano and cand else ("PANEL" if plano else ("CANDELERO" if cand else "NINGUNO"))
		recorrido.append("%s %s" % [nombre, que])
		if plano == cand or plano != quiere_plano:
			vistas_mal.append("%s: %s" % [nombre, que])
		if (inst._vista.destellos_vela.x < 0.0) != quiere_plano:
			vistas_mal.append("%s: destellos en %s" % [nombre, str(inst._vista.destellos_vela)])
		if i < 6:
			await _pulsar(KEY_C)
			await _cuadros(2)
	_dato("(15) las vistas de la C: %s" % " → ".join(recorrido))
	_ok(vistas_mal.is_empty(), "(15) en cada vista de la C sale uno u otro, el que toca, con los destellos en su sitio: %s" % ", ".join(vistas_mal))
	_ok(_nombre_vista() == "SEGUIMIENTO" and _candelero_se_ve() and not _panel_plano()
		and _dif_cajas(_caja_px(), caja_vista0) <= 1.0 and inst._vista.destellos_vela.x >= 0.0,
		"(15) de vuelta en SEGUIMIENTO, el candelero entero, con su caja (%s) y los destellos encima (%s)" % [
		str(_caja_px()), str(inst._vista.destellos_vela)])

	# --- (e) la campana forzada: cargar, armar, tocar
	var son := inst._son
	var r := inst._reglas
	son.oidos.clear()
	inst._al_entrar(int(_idx["orbita"]), 1.0)
	_ok("esquila_carga" in son.oidos, "(e) al cargar suena la esquila: %s" % str(son.oidos))
	await _cuadro()
	_dato("(5) pie con la bola en GALERÍA y la campana llena por ella: «%s»" % _pie("llena"))
	_ok(_pie("llena").begins_with(_rot("orbita") + " · ") and _pie("llena").find("ARMA") > 0,
		"(5) llena por el raíl en que está la bola, el pie lo nombra: «%s»" % _pie("llena"))
	inst._al_salir(Vector2.ZERO, int(_idx["orbita"]))
	_ok(r.armada, "(e) completar el raíl que la llenó la ARMA")
	_ok("esquila_armada" in son.oidos, "(e) al armarse suena esquila_armada: %s" % str(son.oidos))
	await _cuadros(40)
	_ok(inst.marcador.armada, "(e) el marcador la pinta armada")
	_ok(_pie("armada") == _rot("orbita") + " · LA TOCA", "(5) recién salida de GALERÍA, armada: «%s»" % _pie("armada"))
	await _capturar("campana_armada")
	await _segundos(1.0)
	var pie_armada := _pie("armada")
	_dato("(e) pie de la campana armada: «%s»" % pie_armada)
	_ok(pie_armada == inst._quien_la_toca(), "(5) pasado 1,5 s fuera del raíl, el pie de armada vuelve a la tabla tocan: «%s»" % pie_armada)
	son.oidos.clear()
	var t0 := r.toques
	inst._al_salir(Vector2.ZERO, int(_idx["orbita"]))
	_ok(r.toques == t0 + 1, "(e) con la campana armada, completar un raíl que toca TOCA")
	_ok("campanada_chica" in son.oidos, "(e) el toque suena como campanada: %s" % str(son.oidos))
	_ok(not ("rampa_fuerte" in son.oidos), "(e) el toque no suena rampa_fuerte")
	_ok(r.encendida and "vela_enciende" in son.oidos, "(e) el primer toque enciende la vela y suena vela_enciende")
	await _cuadros(2)
	var llama := _llama()
	var dv: Vector2 = inst._vista.destellos_vela
	_dato("(1) llama en %s, destellos de la vela en %s" % [str(llama), str(dv)])
	var hay_mas := false
	for dd: Dictionary in inst._vista._destellos:
		if str(dd["texto"]).begins_with("+"):
			hay_mas = true
	_ok(hay_mas, "(1) el toque saca su destello «+N s»")
	_ok(llama.x >= 0.0 and dv.x >= llama.x + 4.0 and dv.x <= llama.x + 60.0,
		"(1) el destello de la vela sale a la derecha de la llama (llama %s, destello %s)" % [str(llama), str(dv)])
	# Con la vela ALTA y con la vela BAJA: el texto entero (apilado y subiendo) no
	# toca la caja del candelero ni se sale, y sale del mismo punto.
	await _segundos(1.2)
	var vela_guardada := r.vela
	var alta: Array = await _destellos_contra_caja(1.0)
	var baja: Array = await _destellos_contra_caja(0.08)
	r.vela = vela_guardada
	_dato("(1) destellos con la vela alta: salida %s, %d fotogramas encima de la caja, %d fuera; con la vela baja: salida %s, %d y %d. %s %s" % [
		str(alta[0]), alta[1], alta[2], str(baja[0]), baja[1], baja[2], alta[3], baja[3]])
	_ok(int(alta[1]) == 0 and int(alta[2]) == 0, "(1) con la vela ALTA, el texto de los destellos no toca la caja del candelero ni se sale (%d y %d fotogramas: %s)" % [alta[1], alta[2], alta[3]])
	_ok(int(baja[1]) == 0 and int(baja[2]) == 0, "(1) con la vela BAJA, el texto de los destellos no toca la caja del candelero ni se sale (%d y %d fotogramas: %s)" % [baja[1], baja[2], baja[3]])
	_ok((alta[0] as Vector2).x >= 0.0 and (alta[0] as Vector2).distance_to(baja[0] as Vector2) <= 0.5,
		"(1) los destellos salen del mismo punto con la vela alta y con la baja (%s y %s)" % [str(alta[0]), str(baja[0])])
	await _segundos(0.4)
	# (5) un raíl que no está lleno: su pie dice que carga.
	inst._al_entrar(int(_idx["cometa"]), 0.25)
	await _cuadro()
	_ok(_pie("carga").begins_with(_rot("cometa") + " · ") and _pie("carga").find("CARGA") > 0,
		"(5) con la bola en TOBOGÁN y la campana cargando: «%s»" % _pie("carga"))
	inst._al_fallar(int(_idx["cometa"]), "r_dev")
	# Un toque que cumple la hora 1: la hora, y no su campanada suelta.
	_ok(await _armar(), "(e) se arma otra vez")
	if _idx.has("altar"):
		inst._al_entrar(int(_idx["altar"]), 0.5)
		await _cuadro()
		_ok(_pie("armada") == _rot("altar") + " · NO LA TOCA", "(5) armada y en ALTAR, que no la toca: «%s»" % _pie("armada"))
		inst._al_fallar(int(_idx["altar"]), "r_dev")
	else:
		_dato("(5) no hay raíl «altar» en la mesa: %s" % str(_idx.keys()))
	son.oidos.clear()
	var h0 := r.horas_cumplidas
	inst._al_salir(Vector2.ZERO, int(_idx["cometa"]))
	var oidos_hora := son.oidos.duplicate()
	_ok(r.horas_cumplidas == h0 + 1, "(e) el toque grande cumple una hora (%d → %d)" % [h0, r.horas_cumplidas])
	_ok("hora" in oidos_hora, "(e) al cumplir la hora suena «hora»: %s" % str(oidos_hora))
	_ok(not _nuevos(oidos_hora, CAMPANADAS), "(e) el toque que cumple la hora no da su campanada suelta: %s" % str(oidos_hora))
	await _cuadros(45)
	await _capturar("hora_cumplida")
	await _segundos(0.8)
	_ok("campanada_mediana" in son.oidos, "(e) después del golpe de la hora 1 suena 1 campanada: %s" % str(son.oidos))
	_ok(son.oidos.count("campanada_mediana") == 1, "(e) la hora 1 da UNA campanada: %s" % str(son.oidos))
	# El alba (horas_alba = 3): el toque cumple la 2 y la 3. La 2 deja dos
	# campanadas en cola, y el alba las corta.
	_ok(await _armar(), "(e) se arma para el alba")
	son.oidos.clear()
	inst._al_salir(Vector2.ZERO, int(_idx["estacion"]))
	var oidos_alba := son.oidos.duplicate()
	_ok(r.alba and r.horas_cumplidas == 3, "(e) el toque del alba cumple la 3.ª hora (horas %d, alba %s)" % [r.horas_cumplidas, str(r.alba)])
	_ok("alba" in oidos_alba, "(e) el alba suena como «alba»: %s" % str(oidos_alba))
	await _cuadros(2)
	_ok(not ("hora" in _suenan()), "(3) con el alba deja de sonar el golpe de la hora de antes: %s" % str(_suenan()))
	_ok(_jugando() and not r.terminada, "(e) con alba_termina = false la noche sigue")
	await _segundos(3.0)
	_dato("(3) en los 3 s después del alba sonó: %s" % str(son.oidos))
	_ok(not _nuevos(son.oidos, CAMPANADAS), "(3) en los 3 s después del alba no suena ninguna campanada de la hora de antes: %s" % str(son.oidos))
	await _segundos(0.5)
	await _capturar("alba")

	# --- (d) a lanzar y a jugar
	var s_lanza := await _lanzar_a_tope()
	_ok(s_lanza > 0.0, "(d) ESPACIO mantenido y suelto lanza la bola")
	inst.piloto = true
	# El CAMPANARIO deja la bola arriba: se espera a que baje a la nave.
	var abajo := false
	for _i in int(60.0 * FPS):
		await _cuadro()
		if not inst._bola_en_saque() and _zona_bola() == "nave" and inst.mesa.bola_en_peligro().pos.y > 900.0:
			abajo = true
			break
	if abajo:
		await _cuadros(20)
		_dato("(d) bola en la nave: %s, %s" % [_zona_bola(), str(inst.mesa.bola_en_peligro().pos)])
		await _capturar("nave")
	else:
		_dato("(d) la bola no bajó a la nave en 60 s: no hay captura de la nave")
	# (19) Con la bola jugando en la NAVE, la caja del candelero es la del saque.
	_ok(abajo and _dif_cajas(_caja_px(), caja_saque) <= 1.0 and _llama_dentro(),
		"(19) en la NAVE (bola abajo %s), la misma caja que en el saque y la llama en la pantalla (%s, se separan %.2f px, llama %s)" % [
		str(abajo), str(_caja_px()), _dif_cajas(_caja_px(), caja_saque), str(inst._mundo_n.llama_en_pantalla())])
	var arriba := false
	for _i in int(60.0 * FPS):
		await _cuadro()
		if _zona_bola() == "abside" and not inst._bola_en_saque():
			arriba = true
			break
	if arriba:
		await _segundos(1.0)
		_dato("(d) la bola subió al ÁBSIDE: %s, %s" % [_zona_bola(), str(inst.mesa.bola_en_peligro().pos)])
		await _capturar("abside")
	else:
		_dato("(d) la bola no subió al ÁBSIDE en 60 s: no hay captura del ábside")

	# --- (f) bolas perdidas con la vela encendida
	inst.piloto = false
	son.oidos.clear()
	var drena1 := await _esperar_drenaje(90.0)
	_ok(drena1, "(f) se pierde la bola sin piloto")
	_ok("cera_cae" in son.oidos, "(f) bola perdida con la vela encendida: suena cera_cae: %s" % str(son.oidos))
	_ok("drenaje" in son.oidos and not ("pozo" in son.oidos),
		"(23) sin [sonido] cripta, la bola perdida suena con el «drenaje» del 7-dic y no con el pozo: %s" % str(son.oidos))
	var s2 := await _lanzar_a_tope()
	_ok(s2 > 0.0, "(f) se lanza la segunda bola")
	son.oidos.clear()
	var drena2 := await _esperar_drenaje(90.0)
	_ok(drena2 and "cera_cae" in son.oidos, "(f) la segunda bola perdida también suena cera_cae")
	# Con la bola quieta en el carril sale la pista de lanzar; se espera a que
	# hayan salido todas.
	for _i in int(30.0 * FPS):
		var vistos := _avisos.slice(avisos_noche1)
		if inst._pistas_cola.is_empty() and vistos.has(UnaNoche.PISTA_BOLA) and vistos.has(P_LANZAR):
			break
		await _cuadro()
	await _cuadros(10)
	var avisos1: Array[String] = []
	avisos1.assign(_avisos.slice(avisos_noche1))
	_dato("(f) avisos de la noche 1: %s" % str(avisos1))
	_ok(avisos1.count(UnaNoche.PISTA_BOLA) == 1, "(f) la pista de la bola perdida sale UNA vez (%d)" % avisos1.count(UnaNoche.PISTA_BOLA))
	_ok(avisos1.count(UnaNoche.PISTA_CARGA) == 1, "(f) la pista «%s» sale una vez (%d)" % [UnaNoche.PISTA_CARGA, avisos1.count(UnaNoche.PISTA_CARGA)])
	for p in [P_TOQUE, P_ANIMA, P_LANZAR]:
		_ok(avisos1.count(p) == 1, "(4) la pista «%s» sale una vez (%d)" % [p, avisos1.count(p)])
	# En esta noche el mismo toque cumple la penúltima hora y la última: cuando al
	# aviso del alba le toca turno ya ha amanecido, y no sale (sería mentira).
	_ok(avisos1.count(P_ALBA) == 0, "(4) el aviso del alba no sale si cuando le toca ya ha amanecido (%d)" % avisos1.count(P_ALBA))
	_ok(avisos1.find(P_ANIMA) > avisos1.find(P_TOQUE), "(4) la de las ánimas sale detrás de la del toque")
	_ok(_pista_larga == 2, "(4) se ha capturado la pista más larga en pantalla (pista_larga.png)")
	# La de ARMADA no sale si, cuando le toca el turno en la cola, la campana ya no
	# está armada (aquí se arma y se toca en el mismo fotograma): como mucho una.
	var armadas1 := 0
	for a in avisos1:
		if a.begins_with("ARMADA ·"):
			armadas1 += 1
	_ok(armadas1 <= 1, "(f) la pista de ARMADA sale como mucho una vez (%d)" % armadas1)

	# --- (g) una hora a medio dar, y la vela se apaga
	_ok(await _armar(), "(g) se arma antes de apagar")
	son.oidos.clear()
	var h1 := r.horas_cumplidas
	inst._al_salir(Vector2.ZERO, int(_idx["cometa"]))
	_dato("(g) horas %d → %d, sonó %s" % [h1, r.horas_cumplidas, str(son.oidos)])
	var hora_pendiente := r.horas_cumplidas > h1 and "hora" in son.oidos
	await _segundos(0.3)
	son.oidos.clear()
	# Una pista en pantalla y otra esperando: al apagarse la vela se van las dos.
	# (17) La C hasta CENITAL: con OTRA NOCHE (la misma persona) se conserva.
	inst._camara_grande.fija = false
	inst.vista = 0
	await _pulsar(KEY_C)
	await _pulsar(KEY_C)
	var vista_antes_otra := _nombre_vista()
	inst.marcador.avisar("PISTA DE LA SONDA", Color.WHITE)
	inst._pistas_cola.append("PISTA DE LA SONDA EN COLA")
	var f_apaga := _cuadro_n
	r.apagar_ya()
	# (16) Un repique alto en la cifra grande durante el fin (el de una noche
	# buena): la noche nueva no puede empezar enseñándolo.
	r.repique = 6164.0
	_ok("vela_apagada" in son.oidos, "(g) al apagarse suena vela_apagada: %s" % str(son.oidos))
	await _cuadro()
	_ok(inst.marcador._aviso_texto == "" and inst._pistas_cola.is_empty(),
		"(4) al apagarse la vela se va la pista (en pantalla «%s», en cola %s)" % [inst.marcador._aviso_texto, str(inst._pistas_cola)])
	# El primer fotograma con cartel: si sale antes de [fin] apagado, es que hubo
	# cartel durante el apagado.
	var f_cartel := -1
	for _i in 240:
		await _cuadro()
		if inst._vista.hay_cartel():
			f_cartel = _cuadro_n
			break
	_ok(inst._estado == Prueba.Estado.FIN, "(g) apagar_ya → FIN")
	var s_cartel := float(f_cartel - f_apaga) / FPS
	_dato("(g) de vela apagada a cartel de fin: %.3f s ([fin] apagado = 1.0)" % s_cartel)
	_ok(f_cartel > 0 and s_cartel >= 1.0 - 2.0 / FPS, "(g) sin cartel durante [fin] apagado, con cartel después")
	if hora_pendiente:
		_ok(not _nuevos(son.oidos, CAMPANADAS), "(g) al apagarse la vela se cortan las campanadas de la hora a medio dar: %s" % str(son.oidos))
	else:
		_dato("(g) no se pudo dejar una hora a medio dar antes de apagar")
	_ok(inst._vista._titulo == "VISTE EL ALBA", "(g) título del fin con alba: «%s»" % inst._vista._titulo)
	var fin1 := inst._vista._parrafos.duplicate()
	_dato("(g) cartel de fin: %s · %s" % [inst._vista._titulo, " | ".join(fin1)])
	var reloj1 := r.reloj
	var horas1 := r.horas_cumplidas
	var toques1 := r.toques
	_ok(fin1.size() > 0 and fin1[0] == "La noche duró %s." % inst._duracion(reloj1), "(g) la duración del cartel")
	_ok(_hay_parrafo("La campana tocó %d veces." % toques1), "(g) los toques del cartel")
	_ok(_hay_parrafo("NUEVA MEJOR NOCHE"), "(g) la primera noche es la mejor")
	_ok(_opcion("ENTER") == "OTRA NOCHE" and _opcion("ESC") == "PORTADA", "(g) opciones del fin: %s" % str(inst._vista._opciones))
	_ok(inst._vista._pie == "", "(8) el cartel de fin no lleva pie: «%s»" % inst._vista._pie)
	# ENTER durante la espera: no hace nada.
	await _pulsar(KEY_ENTER)
	await _cuadros(2)
	_ok(inst._estado == Prueba.Estado.FIN, "(g) ENTER durante [fin] espera no hace nada")
	# El cartel entra fundiéndose (0,18 s): se captura ya entero, dentro de la espera.
	await _cuadros(12)
	await _capturar("fin")
	for _i in 120:
		if not inst._fin_corre:
			break
		await _cuadro()
	var f_admite := _cuadro_n
	_dato("(g) de vela apagada a teclas admitidas: %.3f s" % (float(f_admite - f_apaga) / FPS))
	_dato("(16) antes de OTRA NOCHE la cifra grande enseña %.0f" % inst.marcador._mostrado)
	# (i) cambia un número entre dos noches: la siguiente va en otro fichero.
	_escribir_cfg({"horas.alba_termina": "true", "horas.horas_alba": "1"})
	_camara_arriba()
	_tecla(KEY_ENTER, true)
	var en2 := -1
	var mostrado_otra := -1.0
	for i in 6:
		await _cuadro()
		if _jugando() and _en_carril():
			en2 = i + 1
			mostrado_otra = inst.marcador._mostrado
			break
	_tecla(KEY_ENTER, false)
	_ok(en2 > 0, "(g) ENTER → JUGANDO con bola en el carril en 6 fotogramas como mucho")
	_ok(inst._camara_grande.alta < 0.05, "(2) OTRA NOCHE empieza con la cámara en la nave (alta %.3f)" % inst._camara_grande.alta)
	var s_carril := float(_cuadro_n - f_apaga) / FPS
	_dato("(g) OTRA NOCHE: de vela apagada a bola en el carril, %.3f s (%d fotogramas tras ENTER)" % [s_carril, en2])
	_ok(s_carril < 2.0, "(g) de vela apagada a bola en el carril, menos de 2 s (%.3f)" % s_carril)
	# Lo que se dibuja en ese primer fotograma (lo deja el marcador en el suyo).
	await _cuadro()
	var m_otra := inst.marcador
	_ok(mostrado_otra == 0.0 and m_otra._mostrado == 0.0 and m_otra._brillo_puntos == 0.0
		and not m_otra.armada and m_otra.carga == 0.0 and m_otra.tocando == 0.0,
		"(16) OTRA NOCHE empieza con la cifra grande a 0 y sin brillo, y la campana en reposo (%.0f al empezar, %.0f dibujado, brillo %.2f, armada %s)" % [
		mostrado_otra, m_otra._mostrado, m_otra._brillo_puntos, str(m_otra.armada)])
	_ok(_nombre_vista() == vista_antes_otra and vista_antes_otra == "CENITAL",
		"(17) OTRA NOCHE (la misma persona) conserva la vista de la C: %s (era %s)" % [_nombre_vista(), vista_antes_otra])
	inst._camara_grande.fija = false
	inst.vista = 0
	var ruta2 := inst._grab.ruta
	_ok(ruta2 != ruta1, "(i) con otro cfg, la noche 2 va en otro fichero")
	_ok(not r.encendida and r.horas_cumplidas == 0 and is_equal_approx(r.vela, 150.0), "(g) la noche nueva empieza limpia (vela %.1f)" % r.vela)
	var s_sale := await _lanzar_a_tope()
	_dato("(g) OTRA NOCHE: de vela apagada a bola fuera del CAMPANARIO con el lanzador a tope, %.3f s (de ellos %.3f pulsando ESPACIO)" % [
		float(_cuadro_n - f_apaga) / FPS, s_sale])

	# --- (e) con alba_termina = true: el toque que amanece acaba la noche
	var drena3 := await _esperar_drenaje(120.0)
	_ok(drena3, "(e) noche 2: la bola vuelve al carril")
	_ok(await _armar(), "(e) noche 2: se arma")
	son.oidos.clear()
	inst._al_salir(Vector2.ZERO, int(_idx["cometa"]))
	var oidos_fin := son.oidos.duplicate()
	_ok(r.alba and r.terminada, "(e) con alba_termina, el toque que amanece acaba la noche (alba %s, terminada %s)" % [str(r.alba), str(r.terminada)])
	_ok("alba" in oidos_fin and "vela_apagada" in oidos_fin, "(e) suenan alba y vela_apagada: %s" % str(oidos_fin))
	_ok(not ("hora" in oidos_fin) and not _nuevos(oidos_fin, CAMPANADAS), "(e) la hora del alba no da golpe ni campanadas: %s" % str(oidos_fin))
	await _segundos(1.2)
	_ok(inst._estado == Prueba.Estado.FIN and inst._vista._titulo == "VISTE EL ALBA", "(e) noche 2 acaba con el cartel del alba")
	for _i in 120:
		if not inst._fin_corre:
			break
		await _cuadro()
	# (16) Con el repique a la vista, ESC: la portada no puede enseñarlo bajando.
	r.repique = 831.0
	for _i in 120:
		await _cuadro()
		if absf(inst.marcador._mostrado - 831.0) < 1.0:
			break
	_dato("(16) antes de la portada la cifra grande enseña %.0f" % inst.marcador._mostrado)
	# Se cambia un número con el juego abierto y se vuelve a la portada: el candelero de
	# la portada ya va con él (las reglas, no solo el texto). Luego se deja como estaba.
	# Y la espera del cartel (`[fin] espera`), que se toma al volver a la portada.
	_escribir_cfg({"horas.alba_termina": "true", "horas.horas_alba": "1", "vela.inicial": "120.0",
		"fin.espera": "0.75"})
	await _pulsar(KEY_ESCAPE)
	var vela_portada: float = r.vela
	var espera_portada: float = inst._fin_espera
	_escribir_cfg({"horas.alba_termina": "true", "horas.horas_alba": "1"})
	_ok(is_equal_approx(vela_portada, 120.0),
		"(g) cambiado vela.inicial con el juego abierto, la portada ya lo enseña en el candelero: se esperaba 120 y salió %.1f" % vela_portada)
	_ok(is_equal_approx(espera_portada, 0.75),
		"(g) cambiado fin.espera con el juego abierto, la portada ya lo toma: se esperaba 0.75 y salió %.2f" % espera_portada)
	var mostrado_portada := inst.marcador._mostrado
	await _cuadro()
	_ok(mostrado_portada == 0.0 and inst.marcador._mostrado == 0.0 and inst.marcador._brillo_puntos == 0.0,
		"(16) la portada empieza con la cifra grande a 0 y sin brillo (%.0f al llegar, %.0f dibujado, brillo %.2f)" % [
		mostrado_portada, inst.marcador._mostrado, inst.marcador._brillo_puntos])
	await _cuadro()
	_ok(inst._estado == Prueba.Estado.QUIEN, "(g) ESC en el fin lleva a la portada")

	# --- (j) los récords en la portada
	var esperado := "DANIEL · %s · %s" % [inst._horas_rotulo(horas1), inst._duracion(reloj1)]
	_ok(_hay_parrafo(esperado), "(j) la portada enseña «%s»: %s" % [esperado, str(_parrafos())])
	# Con un sello posterior: si la sonda va tan deprisa que dos ficheros tienen la
	# misma hora de cambio (al segundo), el desempate es el nombre, que lleva el sello.
	var falsa := _registro.path_join("20991231-235959_OTRA_noche.csv")
	_grabacion_falsa(falsa, "FÁTIMA", 1, 200.4, 2)
	inst._ir_a_quien()
	await _cuadros(2)
	_ok(_hay_parrafo("FÁTIMA · 2 HORAS · 3:20"), "(j) la grabación de FÁTIMA cuenta para FÁTIMA: %s" % str(_parrafos()))
	_ok(_hay_parrafo(esperado), "(j) y DANIEL sigue en la portada")
	_ok(_opcion("ENTER") == "JUGAR COMO FÁTIMA", "(j) ENTER juega como la última que jugó: «%s»" % _opcion("ENTER"))
	DirAccess.remove_absolute(falsa)

	# --- (4) INVITADO, con sus tres noches, sigue viendo pistas
	var falsa_inv := _registro.path_join("20991231-235958_INVITADO_noche.csv")
	_grabacion_falsa(falsa_inv, "INVITADO", 3, 61.0, 0)
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	_dato("(4) noches de INVITADO en los récords: %d" % inst._noches_de("INVITADO"))
	await _pulsar(KEY_O)
	await _cuadros(2)
	_ok(_jugando() and inst._persona == "INVITADO", "(4) la O juega como INVITADO")
	_ok(inst._con_pistas, "(4) INVITADO, con %d noches jugadas, sigue viendo pistas" % inst._noches_de("INVITADO"))
	var ruta_inv := inst._grab.ruta

	# --- (13) la pista de lanzar, en una noche con las pistas sin dar: quieta 2 s,
	# ESPACIO mantenido 2,5 s (no sale: ya se está haciendo) y suelto, que lanza.
	await _segundos(2.0)
	_tecla(KEY_SPACE, true)
	var lanzar_mantenido := 0
	for _i in int(2.5 * FPS):
		await _cuadro()
		if _aviso_en_pantalla(P_LANZAR) or inst._pistas_cola.has(P_LANZAR):
			lanzar_mantenido += 1
	_ok(lanzar_mantenido == 0 and not inst._pistas_dadas.has(P_LANZAR),
		"(13) con ESPACIO mantenido desde los 2 s no sale la pista de lanzar (%d fotogramas en pantalla o en cola, dada %s)" % [
		lanzar_mantenido, str(inst._pistas_dadas.has(P_LANZAR))])
	_tecla(KEY_SPACE, false)
	var lanzar_volando := 0
	for _i in int(4.0 * FPS):
		await _cuadro()
		if _aviso_en_pantalla(P_LANZAR):
			lanzar_volando += 1
		if not inst._bola_en_saque():
			break
	_ok(not inst._bola_en_saque() and lanzar_volando == 0, "(13) soltar lanza la bola, sin la pista (%d fotogramas)" % lanzar_volando)
	# La segunda bola, quieta en el carril: como la primera no la gastó, la recibe.
	var drena_inv := await _esperar_drenaje(90.0)
	_ok(drena_inv, "(13) INVITADO pierde la primera bola y la segunda espera en el carril")
	_ok(not inst._pistas_dadas.has(P_LANZAR), "(13) la primera bola, lanzada a tiempo, no gastó la pista de lanzar")
	var t_segunda := -1.0
	var f_segunda := _cuadro_n
	for _i in int(8.0 * FPS):
		await _cuadro()
		if _aviso_en_pantalla(P_LANZAR):
			t_segunda = float(_cuadro_n - f_segunda) / FPS
			break
	_ok(t_segunda > 0.0, "(13) la segunda bola, quieta en el carril, recibe la pista de lanzar (a los %.2f s)" % t_segunda)
	# Con la pista en pantalla se lanza: al salir la bola del carril, se va.
	var b_inv := inst.mesa.bolas[0]
	var fuera_carril := false
	for _i in 300:
		_tecla(KEY_SPACE, inst.mesa.carga_lanzador < 1.0)
		await _cuadro()
		if not (b_inv.viva and b_inv.en_carril):
			fuera_carril = true
			break
	_tecla(KEY_SPACE, false)
	await _cuadros(2)
	_ok(fuera_carril and not _aviso_en_pantalla(P_LANZAR),
		"(13) la pista de lanzar se va cuando la bola sale del carril (salió %s, en pantalla %s)" % [
		str(fuera_carril), str(_aviso_en_pantalla(P_LANZAR))])

	# --- (14) la pista de ARMADA: con los números de hoy nombra el raíl que no la
	# toca (la ESCALERA; el ALTAR la toca desde el 10-dic); si la tocan todos, la
	# de siempre; si no la toca ninguno, ninguna.
	var hoy := Numeros.new()
	var tocan_hoy := {}
	if hoy.leer("res://cripta3d/una_noche/numeros.cfg"):
		var t_hoy: Dictionary = hoy.tabla("tocan")
		for k: String in t_hoy:
			tocan_hoy[k] = bool(t_hoy[k])
	var tocan_uno := _todos_los_railes(true)
	tocan_uno["altar"] = false
	var tocan_tres := _todos_los_railes(true)
	for n: String in ["altar", "bajada", "gusano"]:
		tocan_tres[n] = false
	var armadas := {"hoy": _armada_con(tocan_hoy), "todos": _armada_con(_todos_los_railes(true)),
		"ninguno": _armada_con(_todos_los_railes(false)), "uno": _armada_con(tocan_uno), "tres": _armada_con(tocan_tres)}
	_dato("(14) la pista de ARMADA: %s" % str(armadas))
	_ok(armadas["hoy"] == P_ARMADA_HOY, "(14) con los números de hoy nombra los que no la tocan (la ESCALERA y, desde el 11-dic, la ESCALINATA; el ALTAR sí, desde el 10-dic): «%s»" % armadas["hoy"])
	_ok(armadas["todos"] == P_ARMADA_TODOS, "(14) si la tocan todos, la de siempre: «%s»" % armadas["todos"])
	_ok(armadas["ninguno"] == "", "(14) si no la toca ninguno, ninguna pista: «%s»" % armadas["ninguno"])
	_ok(armadas["uno"] == P_ARMADA_UNO and armadas["tres"] == P_ARMADA_POCOS,
		"(14) con uno fuera lo nombra, con tres o más «NO TODOS VALEN»: «%s», «%s»" % [armadas["uno"], armadas["tres"]])
	# Y en pantalla, con la mesa parada para que ningún raíl la toque antes de su turno.
	inst.set_physics_process(false)
	_ok(await _armar(), "(14) se arma con la mesa parada")
	var armada_en_pantalla := ""
	for _i in int(12.0 * FPS):
		await _cuadro()
		if inst.marcador._aviso_texto.begins_with("ARMADA ·") and _aviso_en_pantalla(inst.marcador._aviso_texto):
			armada_en_pantalla = inst.marcador._aviso_texto
			break
	await _cuadros(30)
	await _capturar("pista_armada")
	_ok(armada_en_pantalla == P_ARMADA_ESCENA, "(14) en pantalla, con los números de la sonda, la pista de ARMADA nombra los dos que no la tocan: «%s»" % armada_en_pantalla)
	inst.set_physics_process(true)
	await _pulsar(KEY_P)
	await _cuadros(1)
	await _pulsar(KEY_ESCAPE)
	await _cuadros(2)
	_ok(inst._estado == Prueba.Estado.QUIEN, "(4) INVITADO deja la noche y vuelve a la portada")
	DirAccess.remove_absolute(falsa_inv)

	# --- (7) no se puede guardar
	var no_carpeta := SOLO_AQUI.path_join("no_es_carpeta")
	var fh := FileAccess.open(no_carpeta, FileAccess.WRITE)
	fh.store_string("esto es un fichero, no una carpeta\n")
	fh.close()
	var n_csv := _csvs().size()
	inst._dir_registro = no_carpeta.path_join("grab")
	await _pulsar(KEY_D)
	await _cuadros(15)
	_ok(inst._estado == Prueba.Estado.FIN and inst._vista._titulo == "NO SE PUEDE GUARDAR",
		"(7) sin poder grabar no se juega (estado %d, «%s»)" % [inst._estado, inst._vista._titulo])
	_ok(_hay_parrafo("Sin guardar lo que pasa, la noche no cuenta, así que no se juega. Mira que la carpeta exista y se pueda escribir en ella."),
		"(7) el cartel dice por qué con las palabras de la noche: %s" % str(_parrafos()))
	_ok(_opcion("ESC") == "VOLVER A LA PORTADA", "(7) la ESC dice «VOLVER A LA PORTADA»: «%s»" % _opcion("ESC"))
	await _capturar("no_guardar")
	await _pulsar(KEY_ESCAPE)
	await _cuadros(2)
	_ok(inst._estado == Prueba.Estado.QUIEN, "(7) ESC vuelve a la portada")
	inst._dir_registro = _registro
	DirAccess.remove_absolute(no_carpeta)
	_ok(_csvs().size() == n_csv, "(7) y no ha grabado nada")

	# --- (10) sin manos y sin --registro=: no se juega sola
	if inst.has_method("_falta_registro"):
		var f1: bool = inst.call("_falta_registro", PackedStringArray(["--auto=noche:2"]))
		var f2: bool = inst.call("_falta_registro", PackedStringArray(["--auto=noche:2", "--registro=C:/x"]))
		var f3: bool = inst.call("_falta_registro", PackedStringArray(["--persona=DANIEL"]))
		_ok(f1 and not f2 and not f3, "(10) --auto sin --registro se detecta (%s, %s, %s)" % [str(f1), str(f2), str(f3)])
		var n0 := _csvs().size()
		inst.set("_auto_sin_registro", true)
		inst._auto.append({"modo": "noche", "valor": 1.0})
		inst._automatico = true
		inst._persona = "AUTOMATICO"
		inst._siguiente_auto()
		await _cuadros(3)
		_ok(inst._estado == Prueba.Estado.QUIEN and not inst._automatico and inst._auto.is_empty()
			and _csvs().size() == n0, "(10) sin --registro la escena no juega sola: se queda en la portada (estado %d, auto %s)" % [
			inst._estado, str(inst._automatico)])
		inst.set("_auto_sin_registro", false)
	else:
		_ok(false, "(10) la escena no sabe si falta --registro= con --auto=")
	# --- (10) el seguro del 11-dic (commit f3b6ce9): lo que lanza godot3d.py lleva la
	# variable CASCABEL_REGISTRO_AUTOMATICO y, con ella, la carpeta de grabar por defecto
	# es esa, no la de las partidas de verdad. Solo se pregunta la ruta: no se crea ni se
	# escribe nada en ninguna de las dos. La variable se deja como estaba.
	var var_paso := "CASCABEL_REGISTRO_AUTOMATICO"
	var paso_antes := OS.get_environment(var_paso)
	var paso_prueba := SOLO_AQUI.path_join("paso_que_no_se_crea")
	OS.set_environment(var_paso, paso_prueba)
	var con_var := Telemetria.carpeta_por_defecto()
	OS.unset_environment(var_paso)
	var sin_var := Telemetria.carpeta_por_defecto().replace("\\", "/")
	if paso_antes != "":
		OS.set_environment(var_paso, paso_antes)
	_ok(con_var == paso_prueba and not DirAccess.dir_exists_absolute(paso_prueba),
		"(10) con CASCABEL_REGISTRO_AUTOMATICO puesta, la carpeta por defecto es la suya: «%s»" % con_var)
	_ok(sin_var.ends_with("/cascabel-prueba") and sin_var != con_var,
		"(10) sin la variable, la carpeta por defecto es la de siempre: «%s»" % sin_var)
	_ok(OS.get_environment(var_paso) == paso_antes,
		"(10) y la variable queda como estaba («%s»)" % OS.get_environment(var_paso))

	# --- (6) las frases del cartel de fin
	var guarda_persona := inst._persona
	var ninguna := _frases_fin(0, 0.0, {})
	_ok(ninguna.size() > 1 and ninguna[1] == "No cumpliste ninguna hora ni llegaste a encender ninguna ánima.",
		"(6) sin horas ni ánimas: «%s»" % (ninguna[1] if ninguna.size() > 1 else ""))
	var una := _frases_fin(0, 5.0 / 6.0, {})
	_ok(una.size() > 1 and una[1] == "No cumpliste ninguna hora. Te faltó 1 ánima de 6 para la primera.",
		"(6) sin horas, falta 1: «%s»" % (una[1] if una.size() > 1 else ""))
	var tres := _frases_fin(0, 0.5, {})
	_ok(tres.size() > 1 and tres[1] == "No cumpliste ninguna hora. Te faltaron 3 de 6 ánimas para la primera.",
		"(6) sin horas, faltan 3: «%s»" % (tres[1] if tres.size() > 1 else ""))
	var h1_3 := _frases_fin(1, 0.5, {})
	_ok(h1_3.size() > 1 and h1_3[1] == "Cumpliste 1 hora. Te faltaron 3 de 6 ánimas para la segunda.",
		"(6) 1 hora, faltan 3: «%s»" % (h1_3[1] if h1_3.size() > 1 else ""))
	var h2_1 := _frases_fin(2, 5.0 / 6.0, {})
	_ok(h2_1.size() > 1 and h2_1[1] == "Cumpliste 2 horas. Te faltó 1 ánima de 6 para la tercera.",
		"(6) 2 horas, falta 1: «%s»" % (h2_1[1] if h2_1.size() > 1 else ""))
	var h2_0 := _frases_fin(2, 0.0, {})
	_ok(h2_0.size() > 1 and h2_0[1] == "Cumpliste 2 horas.", "(6) 2 horas sin ánimas: «%s»" % (h2_0[1] if h2_0.size() > 1 else ""))
	# Con el alba: «las 3 horas», pero con el alba en la primera «la primera hora», no «las 1 horas».
	var alba_1 := _frases_fin(1, 0.0, {}, "SONDA", 1)
	var alba_1_mas := _frases_fin(3, 0.0, {}, "SONDA", 1)
	var alba_3 := _frases_fin(3, 0.0, {}, "SONDA", 3)
	var alba_3_mas := _frases_fin(5, 0.0, {}, "SONDA", 3)
	var alba_2 := _frases_fin(2, 0.0, {}, "SONDA", 2)
	_ok(alba_1.size() > 1 and alba_1[1] == "Cumpliste la primera hora.",
		"(6) con el alba en la primera hora: «%s»" % (alba_1[1] if alba_1.size() > 1 else ""))
	_ok(alba_1_mas.size() > 1 and alba_1_mas[1] == "Cumpliste la primera hora y 2 más.",
		"(6) con el alba en la primera hora y 2 de más: «%s»" % (alba_1_mas[1] if alba_1_mas.size() > 1 else ""))
	_ok(alba_3.size() > 1 and alba_3[1] == "Cumpliste las 3 horas." and alba_2.size() > 1 and alba_2[1] == "Cumpliste las 2 horas.",
		"(6) con otras cifras, como siempre: «%s» y «%s»" % [(alba_3[1] if alba_3.size() > 1 else ""), (alba_2[1] if alba_2.size() > 1 else "")])
	_ok(alba_3_mas.size() > 1 and alba_3_mas[1] == "Cumpliste las 3 horas y 2 más.",
		"(6) con el alba en la tercera y 2 de más: «%s»" % (alba_3_mas[1] if alba_3_mas.size() > 1 else ""))
	var mejor := _frases_fin(0, 0.0, {"noches": 1, "mejor_horas": 0, "mejor_segundos": 80.0, "alba": false})
	_ok("Tu mejor noche: ninguna hora, 1:20." in mejor, "(6) la mejor noche sin horas: %s" % str(mejor))
	# (18) El INVITADO puede ser cada vez otra persona: su mejor noche es «de un
	# invitado», no «tuya». DANIEL y FÁTIMA siguen como siempre.
	var previo_inv := {"noches": 2, "mejor_horas": 2, "mejor_segundos": 370.0, "alba": false}
	var inv_nueva := _frases_fin(0, 0.0, {}, "INVITADO")
	var inv_peor := _frases_fin(0, 0.0, previo_inv, "INVITADO")
	var inv_cero := _frases_fin(0, 0.0, {"noches": 1, "mejor_horas": 0, "mejor_segundos": 80.0, "alba": false}, "INVITADO")
	_ok(INVITADO_NUEVA in inv_nueva and not ("NUEVA MEJOR NOCHE" in inv_nueva),
		"(18) la primera noche de un INVITADO: «%s»: %s" % [INVITADO_NUEVA, str(inv_nueva)])
	_ok("La mejor noche de un invitado: 2 horas, 6:10." in inv_peor, "(18) un INVITADO que no la mejora: %s" % str(inv_peor))
	_ok("La mejor noche de un invitado: ninguna hora, 1:20." in inv_cero, "(18) y sin horas: %s" % str(inv_cero))
	var otros_bien := true
	var otros := PackedStringArray()
	for quien: String in ["DANIEL", "FÁTIMA"]:
		var nueva := _frases_fin(0, 0.0, {}, quien)
		var peor := _frases_fin(0, 0.0, previo_inv, quien)
		otros.append("%s %s / %s" % [quien, nueva[nueva.size() - 1], peor[peor.size() - 1]])
		if not ("NUEVA MEJOR NOCHE" in nueva) or not ("Tu mejor noche: 2 horas, 6:10." in peor):
			otros_bien = false
	_ok(otros_bien, "(18) DANIEL y FÁTIMA siguen con «NUEVA MEJOR NOCHE» y «Tu mejor noche: …»: %s" % ", ".join(otros))
	inst._persona = guarda_persona
	inst._ir_a_quien()
	await _cuadros(2)

	# --- (h) pausa y portada, con una hora a medio dar
	await _pulsar(KEY_D)
	await _cuadros(2)
	_ok(_jugando(), "(h) D empieza la noche 3")
	var ruta3 := inst._grab.ruta
	# (13) Un toque corto de ESPACIO (2 fotogramas), que es lo que hace quien juega
	# al «soltar sin lanzar»: el lanzador lanza flojo, la bola sube un poco por el
	# carril y vuelve, sin salir de él. El reloj del saque vuelve a 0 al cargar: la
	# pista sale a los 3 s de soltar, no antes.
	_dato("(13) noche 3 de DANIEL con pistas: %s" % str(inst._con_pistas))
	await _segundos(2.0)
	var b_toque := inst.mesa.bolas[0]
	var y_toque := b_toque.pos.y
	var y_min_toque := y_toque
	var lanzar_al_cargar := 0
	var fuera_toque := 0
	_tecla(KEY_SPACE, true)
	for _i in 2:
		await _cuadro()
		if _aviso_en_pantalla(P_LANZAR):
			lanzar_al_cargar += 1
		if not _en_carril():
			fuera_toque += 1
	_tecla(KEY_SPACE, false)
	var f_suelta := _cuadro_n
	var t_lanzar := -1.0
	var quieta_toque := -1.0
	for _i in int(5.0 * FPS):
		await _cuadro()
		if not _en_carril():
			fuera_toque += 1
		y_min_toque = minf(y_min_toque, b_toque.pos.y)
		if quieta_toque < 0.0 and _cuadro_n - f_suelta > 5 and _en_carril() and b_toque.vel.length() < 1.0:
			quieta_toque = float(_cuadro_n - f_suelta) / FPS
		if _aviso_en_pantalla(P_LANZAR):
			t_lanzar = float(_cuadro_n - f_suelta) / FPS
			break
	_dato("(13) toque corto de ESPACIO: la bola sube de y %.1f a %.1f, %d fotogramas fuera del carril, quieta otra vez a los %.2f s, pista a los %.2f s" % [
		y_toque, y_min_toque, fuera_toque, quieta_toque, t_lanzar])
	_ok(y_min_toque < y_toque - 1.0 and fuera_toque == 0 and _en_carril(),
		"(13) tras un toque corto de ESPACIO la bola sube un poco y no sale del carril en ningún fotograma (de y %.1f a %.1f, %d fuera)" % [
		y_toque, y_min_toque, fuera_toque])
	_ok(lanzar_al_cargar == 0 and t_lanzar >= 2.9 and t_lanzar <= 3.5,
		"(13) cargando no sale la pista de lanzar (%d fotogramas); tras un toque corto de ESPACIO, sale a los 3 s de soltar (%.2f s)" % [
		lanzar_al_cargar, t_lanzar])
	_ok(await _armar(), "(h) se arma")
	son.oidos.clear()
	inst._al_salir(Vector2.ZERO, int(_idx["cometa"]))
	_ok("hora" in son.oidos, "(h) el toque cumple la hora 1: %s" % str(son.oidos))
	await _segundos(0.2)
	await _pulsar(KEY_P)
	await _cuadros(1)
	_ok(inst._estado == Prueba.Estado.PAUSA, "(h) P pausa")
	_ok(_parrafos().size() == 1 and _parrafos()[0] == "La vela y la mesa están paradas.", "(7) la pausa dice: %s" % str(_parrafos()))
	_ok(_opcion("ENTER") == "SEGUIR" and _opcion("ESC") == "DEJAR LA NOCHE" and _explica("ESC") == PAUSA_EXPLICA,
		"(7) opciones de la pausa: %s" % str(inst._vista._opciones))
	son.oidos.clear()
	var sonando_en_pausa := 0
	var ej_pausa := PackedStringArray()
	for _i in int(1.5 * FPS):
		await _cuadro()
		var ahora := _suenan()
		if not ahora.is_empty():
			sonando_en_pausa += 1
			ej_pausa = ahora
	_dato("(h) con la hora 1 a medio dar y la PAUSA puesta, suena: %s (%d fotogramas con algo sonando: %s)" % [
		str(son.oidos), sonando_en_pausa, str(ej_pausa)])
	_ok(not _nuevos(son.oidos, CAMPANADAS), "(3) en la pausa no sale ninguna campanada de la cola: %s" % str(son.oidos))
	_ok(sonando_en_pausa == 0, "(3) en la pausa no suena nada (%d fotogramas, %s)" % [sonando_en_pausa, str(ej_pausa)])
	_ok(int(son.get("_cola_pendientes")) == 1, "(3) la campanada que faltaba sigue en la cola (%d)" % int(son.get("_cola_pendientes")))
	await _capturar("pausa")
	await _pulsar(KEY_P)
	await _cuadros(1)
	_ok(_jugando(), "(7) P también sigue")
	son.oidos.clear()
	await _segundos(1.5)
	_ok("campanada_mediana" in son.oidos, "(3) al seguir suena la campanada que esperaba: %s" % str(son.oidos))
	_ok(await _armar(), "(h) se arma otra vez")
	son.oidos.clear()
	inst._al_salir(Vector2.ZERO, int(_idx["cometa"]))
	_ok("hora" in son.oidos and r.horas_cumplidas == 2, "(h) el toque cumple la hora 2: %s" % str(son.oidos))
	# (4) La penúltima hora, sin amanecer: el aviso del alba SÍ sale (cuando le toca
	# turno en la cola, detrás de las pistas de esta noche).
	var avisos_h := _avisos.size()
	var alba_visto := false
	for _i in int(40.0 * FPS):
		await _cuadro()
		if _avisos.slice(avisos_h).has(P_ALBA):
			alba_visto = true
			break
	_ok(alba_visto and not r.alba, "(4) cumplida la penúltima hora sin amanecer, el aviso del alba sale (visto %s, alba %s, avisos %s)" % [
		str(alba_visto), str(r.alba), str(_avisos.slice(avisos_h))])
	await _segundos(0.3)
	# (17) La C hasta el ÁBSIDE: al dejar la noche y elegir a otra persona, se
	# empieza en SEGUIMIENTO, y la portada no enseña el rótulo de la cámara.
	inst._camara_grande.fija = false
	inst.vista = 0
	for _i in 5:
		await _pulsar(KEY_C)
	await _cuadros(2)
	var vista_dejada := _nombre_vista()
	inst.marcador.avisar("PISTA DE LA SONDA 2", Color.WHITE)
	await _pulsar(KEY_P)
	await _cuadros(1)
	son.oidos.clear()
	_dato("(h) al dejar la noche suena: %s" % str(_suenan()))
	await _pulsar(KEY_ESCAPE)
	await _cuadros(2)
	_ok(inst._estado == Prueba.Estado.QUIEN, "(h) P y ESC → portada")
	_ok(_suenan().is_empty(), "(3) al volver a la portada no queda nada sonando: %s" % str(_suenan()))
	_ok(inst.marcador._aviso_texto == "", "(4) al volver a la portada se va la pista: «%s»" % inst.marcador._aviso_texto)
	var titulo_fin_visto := false
	var sonando_portada := 0
	var rotulo_portada := 0
	var rotulo_ej := ""
	for _i in int(3.0 * FPS):
		await _cuadro()
		if inst._vista._titulo in TITULOS_FIN or inst._fin_corre or inst._estado != Prueba.Estado.QUIEN:
			titulo_fin_visto = true
		if not _suenan().is_empty():
			sonando_portada += 1
		if inst.marcador._vista_t <= 2.6:
			rotulo_portada += 1
			rotulo_ej = inst.marcador._vista
	_ok(not titulo_fin_visto, "(h) pasados 3 s en la portada no ha salido ningún cartel de fin")
	_ok(sonando_portada == 0, "(h) en los 3 s de portada no suena nada (%d fotogramas)" % sonando_portada)
	_ok(vista_dejada == "ÁBSIDE" and _nombre_vista() == "SEGUIMIENTO",
		"(17) la noche se dejó en el %s y la portada vuelve a SEGUIMIENTO (%s)" % [vista_dejada, _nombre_vista()])
	_ok(rotulo_portada == 0, "(17) la portada no enseña el rótulo de la cámara (%d fotogramas, «CÁMARA · %s»)" % [rotulo_portada, rotulo_ej])

	# --- (15) el panel plano sustituye al candelero SOLO mientras se juega y en la
	# pausa. En la portada y en el fin, el candelero en todas las vistas (apagado en
	# el fin). Se mira lo dibujado, fotograma a fotograma, en una sesión de INVITADO
	# que luego se borra (no cuenta para lo de abajo). Y (13) la pista de lanzar que
	# espera en la cola mientras se empieza a cargar.
	await _ir_a_vista("RASANTE")
	await _cuadros(30)
	_ok(inst._estado == Prueba.Estado.QUIEN and _nombre_vista() == "RASANTE" and _candelero_se_ve()
		and not _panel_plano() and inst._mundo_n.candelero_en_pantalla().has_area(),
		"(15) la portada con la C hasta RASANTE enseña el candelero, con su caja, y no el panel (estado %d, %s, candelero %s, panel %s)" % [
		inst._estado, _nombre_vista(), str(_candelero_se_ve()), str(_panel_plano())])
	await _capturar("portada_rasante")
	await _pulsar(KEY_O)
	await _cuadros(2)
	_ok(_jugando() and inst._persona == "INVITADO" and inst._con_pistas and _nombre_vista() == "RASANTE",
		"(15) la O juega como INVITADO, con pistas, en RASANTE (%s, %s)" % [inst._persona, _nombre_vista()])
	var ruta_vistas := inst._grab.ruta
	# (13) Otra pista en pantalla a los 2,5 s: la de lanzar entra en la cola a los 3 y
	# le toca a los 6,5. Se carga de 6,3 a 6,7 (la bola sube y vuelve al carril):
	# cuando le toca turno se está cargando, así que no sale, y sale a los 3 s de
	# soltar.
	var f_cola := _cuadro_n
	await _segundos(2.5)
	inst._pista(UnaNoche.PISTA_CARGA)
	var en_cola := false
	var cola_cargando := 0
	var cola_fuera := 0
	var cola_veces := 0
	var cola_antes := false
	var t_carga := -1.0
	var t_suelta := -1.0
	var t_cola := -1.0
	for _i in int(11.5 * FPS):
		await _cuadro()
		var t := float(_cuadro_n - f_cola) / FPS
		if inst._pistas_cola.has(P_LANZAR):
			en_cola = true
		if t_carga < 0.0 and t >= 6.3:
			t_carga = t
			_tecla(KEY_SPACE, true)
		if t_suelta < 0.0 and t >= 6.7:
			t_suelta = t
			_tecla(KEY_SPACE, false)
		if not _en_carril():
			cola_fuera += 1
		var ahora := _aviso_en_pantalla(P_LANZAR)
		if ahora and (inst.mesa.cargando or inst.mesa.carga_lanzador > 0.0):
			cola_cargando += 1
		if ahora and not cola_antes:
			cola_veces += 1
			if t_cola < 0.0:
				t_cola = t
		cola_antes = ahora
	_dato("(13) la pista de lanzar en la cola: en cola %s · carga a %.2f, suelta a %.2f · sale a los %.2f s (%d veces), %d fotogramas cargando, %d fuera del carril" % [
		str(en_cola), t_carga, t_suelta, t_cola, cola_veces, cola_cargando, cola_fuera])
	_ok(en_cola and cola_cargando == 0 and cola_fuera == 0 and cola_veces == 1 and t_cola >= t_suelta + 2.8 and t_cola <= t_suelta + 3.5,
		"(13) la pista de lanzar que esperaba en la cola no sale mientras se carga, y sale a los 3 s de soltar (en cola %s, a los %.2f s, soltó a los %.2f; %d fotogramas cargando, %d veces)" % [
		str(en_cola), t_cola, t_suelta, cola_cargando, cola_veces])
	# La pausa en RASANTE: el panel, y no el candelero.
	_traza.clear()
	_trazar = true
	await _pulsar(KEY_P)
	await _cuadros(20)
	_trazar = false
	var pausa_r := _en_traza(Prueba.Estado.PAUSA)
	_ok(inst._estado == Prueba.Estado.PAUSA and int(pausa_r[0]) > 0 and int(pausa_r[1]) == int(pausa_r[0]) and int(pausa_r[2]) == 0,
		"(15) la pausa en RASANTE enseña el panel y no el candelero en todos sus fotogramas (%s: %d fotogramas, %d con panel, %d con candelero)" % [
		pausa_r[4], pausa_r[0], pausa_r[1], pausa_r[2]])
	await _capturar("pausa_rasante")
	await _pulsar(KEY_ENTER)
	await _cuadros(2)
	# El fin en RASANTE, CORO y PLAZA: el candelero apagado, con su caja, y no el
	# panel, desde el primer fotograma del fin. Y ENTER: otra noche en la misma vista,
	# con el panel otra vez y sin el candelero, desde su primer fotograma.
	var fines := PackedStringArray()
	for nombre: String in VISTAS_PLANAS:
		await _ir_a_vista(nombre)
		await _cuadros(5)
		var vista_fin := _nombre_vista()
		var fin: Array = await _fin_en_vista()
		fines.append("%s: %d fotogramas, %d con panel, %d con candelero, %d con caja, brillo %.2f" % [
			vista_fin, fin[0], fin[1], fin[2], fin[3], fin[5]])
		_ok(vista_fin == nombre and _nombre_vista() == nombre and _fin_con_candelero(fin),
			"(15) el fin en %s enseña el candelero apagado, con su caja, y no el panel, desde su primer fotograma (%s: %d fotogramas, %d con panel, %d con candelero, %d con caja, brillo %.2f)" % [
			nombre, fin[4], fin[0], fin[1], fin[2], fin[3], fin[5]])
		await _capturar("fin_" + nombre.to_lower())
		_traza.clear()
		_trazar = true
		await _pulsar(KEY_ENTER)
		await _cuadros(10)
		_trazar = false
		var otra := _en_traza(Prueba.Estado.JUGANDO)
		_ok(_jugando() and _nombre_vista() == nombre and int(otra[0]) > 0 and int(otra[1]) == int(otra[0]) and int(otra[2]) == 0,
			"(15) ENTER desde el fin en %s: OTRA NOCHE en %s, con el panel y sin el candelero desde su primer fotograma (%d fotogramas, %d con panel, %d con candelero)" % [
			nombre, _nombre_vista(), otra[0], otra[1], otra[2]])
	_dato("(15) los fines: %s" % " · ".join(fines))
	# La pausa en SEGUIMIENTO: el candelero, y no el panel.
	await _ir_a_vista("SEGUIMIENTO")
	_traza.clear()
	_trazar = true
	await _pulsar(KEY_P)
	await _cuadros(20)
	_trazar = false
	var pausa_s := _en_traza(Prueba.Estado.PAUSA)
	_ok(inst._estado == Prueba.Estado.PAUSA and int(pausa_s[0]) > 0 and int(pausa_s[1]) == 0 and int(pausa_s[2]) == int(pausa_s[0]),
		"(15) la pausa en SEGUIMIENTO enseña el candelero y no el panel en todos sus fotogramas (%d fotogramas, %d con panel, %d con candelero)" % [
		pausa_s[0], pausa_s[1], pausa_s[2]])
	await _pulsar(KEY_ENTER)
	await _cuadros(2)
	# De la pausa en RASANTE a la portada con ESC: el candelero, y no el panel.
	await _ir_a_vista("RASANTE")
	await _pulsar(KEY_P)
	await _cuadros(5)
	_traza.clear()
	_trazar = true
	await _pulsar(KEY_ESCAPE)
	await _cuadros(10)
	_trazar = false
	var portada_esc := _en_traza(Prueba.Estado.QUIEN)
	_ok(inst._estado == Prueba.Estado.QUIEN and int(portada_esc[0]) > 0 and int(portada_esc[1]) == 0 and int(portada_esc[2]) == int(portada_esc[0]),
		"(15) de la pausa en RASANTE a la portada con ESC: el candelero y no el panel desde su primer fotograma (%d fotogramas, %d con panel, %d con candelero)" % [
		portada_esc[0], portada_esc[1], portada_esc[2]])
	# La sesión de INVITADO se borra: lo de abajo cuenta sus grabaciones y récords.
	DirAccess.remove_absolute(ruta_vistas)
	inst._ir_a_quien()
	await _cuadros(2)

	# --- (20) sin manos y con tope (lo que hacen `--auto=noche:1 --tope-noche=15`,
	# con `--auto-espera=3` para dar tiempo al cartel): la noche se apaga hacia los
	# 15 s, sale el cartel de fin y la sesión sin manos se cierra.
	inst._tope_noche = 15.0
	inst._auto_cartel = 3.0
	inst._auto.append({"modo": "noche", "valor": 1.0})
	inst._automatico = true
	inst._persona = "AUTOMATICO"
	inst._siguiente_auto()
	var reloj_apagada := -1.0
	var fin_auto := ""
	var fin_auto_p := PackedStringArray()
	var cerrada_auto := false
	for _i in int(30.0 * FPS):
		await _cuadro()
		if reloj_apagada < 0.0 and inst._reglas.terminada:
			reloj_apagada = inst._reglas.reloj
		if fin_auto == "" and inst._estado == Prueba.Estado.FIN and inst._vista.hay_cartel() \
				and inst._vista._titulo in TITULOS_FIN:
			fin_auto = inst._vista._titulo
			fin_auto_p = inst._vista._parrafos.duplicate()
			await _capturar("fin_sin_manos")
		if not inst._automatico:
			cerrada_auto = true
			break
	# El fichero se abre al empezar el tramo y su ruta se queda al cerrarlo.
	var ruta_auto := inst._grab.ruta
	_dato("(20) sin manos con tope 15: apagada a los %.3f s, cartel «%s» %s" % [reloj_apagada, fin_auto, str(fin_auto_p)])
	_ok(reloj_apagada >= 15.0 and reloj_apagada < 15.1, "(20) sin manos con tope 15, la noche se apaga a los 15 s (%.3f)" % reloj_apagada)
	_ok(fin_auto == "LA VELA SE APAGA" and fin_auto_p.size() > 0 and fin_auto_p[0] == "La noche duró 0:15.",
		"(20) y sale el cartel de fin: «%s» %s" % [fin_auto, str(fin_auto_p)])
	_ok(cerrada_auto and inst._vista._titulo == "PRUEBA SIN MANOS · HECHA",
		"(20) y la sesión sin manos se cierra («%s»)" % inst._vista._titulo)
	inst._tope_noche = 0.0
	inst._auto_cartel = 0.4
	inst._persona = ""
	inst._ir_a_quien()
	await _cuadros(2)

	# --- (22) LOS INTERRUPTORES DEL 11-DIC. Seis interruptores nuevos de numeros.cfg
	# ([ayuda] pistas_campana, [pantalla] letrero_campana y segundos_vela, [sala] disco,
	# bocas_arden y campanilla). `BASE` lleva los del 7-dic, que es lo que miran todos los
	# bloques de arriba; aquí se prueba una noche con los de HOY (los de numeros.cfg) y otra
	# con los del 7-dic: que llegan a la escena y que cada uno hace lo que dice. Las
	# grabaciones de estas dos noches se borran al acabar (lo de abajo cuenta las suyas).
	var csv_antes_22 := _csvs()
	var hoy_22 := {"ayuda.pistas_campana": "false", "pantalla.letrero_campana": "false",
		"pantalla.segundos_vela": "false", "sala.disco": "true", "sala.bocas_arden": "true",
		"sala.campanilla": "false"}
	# La portada de verdad con los de hoy, en la captura.
	_escribir_cfg(hoy_22)
	inst._ruta_portada = UnaNoche.RUTA_PORTADA
	inst._ir_a_quien()
	await _cuadros(30)
	await _capturar("portada_de_hoy")
	var alto_hoy := _alto_del_cartel()
	_dato("(22) la portada de hoy, con portada.txt: %s · %.0f px de alto" % [str(_parrafos()), alto_hoy])
	_ok(alto_hoy <= minf(inst._vista.size.y, 1080.0) - 12.0,
		"(22) la portada de verdad (portada.txt) cabe entera en 1920x1080: %.0f px" % alto_hoy)
	await _interruptores(true, hoy_22)
	await _interruptores(false, {})
	for f in _csvs():
		if not (f in csv_antes_22):
			DirAccess.remove_absolute(f)
	_ok(_csvs() == csv_antes_22, "(22) las grabaciones del bloque se han borrado: quedan %s" % str(_csvs()))
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)

	# --- (23) EL SONIDO DE CRIPTA (paso 2, la campana). `BASE` lo lleva apagado, que es
	# el sonido del 7-dic (y (l) mira que en toda la sonda no suena nada de cripta); aquí
	# una noche con `[sonido] cripta` = true, cada suceso forzado a mano como en (e). La
	# llamada, a 2 s para no esperar 8; las ánimas por hora, enormes, para que el toque
	# no cumpla la hora (con hora no hay campanada suelta ni chorro); y el bumper paga,
	# para que un golpe sume. Los otros cuatro números del sonido, con un valor distinto del
	# de serie, para ver que llegan. La grabación del bloque se borra al acabar.
	var csv_antes_23 := _csvs()
	await _sonido_cripta({"sonido.cripta": "true", "sonido.llamada_cada_s": "2.0",
		"sonido.latido_en_saque": "false", "sonido.llamada_arriba": "false",
		"sonido.llamada_db": "-4.0", "sonido.ensena_db": "1.5", "sonido.agache_db": "-5.0",
		"horas.animas_por_hora": "100000.0", "piezas.bumper": "2000"})
	for f in _csvs():
		if not (f in csv_antes_23):
			DirAccess.remove_absolute(f)
	_escribir_cfg()
	inst._ir_a_quien()
	# Lo oído en el bloque no cuenta para (l), que mira lo que suena SIN cripta.
	inst._son.oidos.clear()
	await _cuadros(2)
	# El sonido toma los números al empezar la noche siguiente (`_preparar_mesa`); aquí,
	# que el fichero releído ya lo dice. Lo que suene después lo mira (l).
	_ok(inst._num.dame("sonido", "cripta", true) == false,
		"(23) al volver a la portada con los números de BASE, el fichero releído dice cripta = false")
	# --- (24) LA MESA DE CRIPTA (paso 4). `BASE` la lleva apagada (los golpes del 7-dic, y
	# (l) mira que en toda la sonda no suena nada de ella); aquí una noche con `cripta` y
	# `mesa_cripta` en true, jugada por el piloto, y los otros cinco números al revés de
	# los de serie para ver que llegan. La grabación del bloque se borra al acabar.
	var csv_antes_24 := _csvs()
	await _sonido_mesa({"sonido.cripta": "true", "sonido.mesa_cripta": "true",
		"sonido.braseros_afinados": "true", "sonido.mesa_db": "-2.0", "sonido.pala_db": "-4.5",
		"sonido.sala_db": "3.0", "sonido.tope_rafaga": "5",
		# Y las cinco del 17-dic, encendidas, para ver que llegan (en 25 s de piloto no sale el
		# cartel del final, y lo demás que mira el bloque no cambia con ellas).
		"sonido.agache_hora": "true", "sonido.aire_calla_al_final": "true",
		"sonido.primera_bola_suena": "true", "sonido.dianas_sueltas": "true",
		"sonido.campanada_por_valor": "true"})
	for f in _csvs():
		if not (f in csv_antes_24):
			DirAccess.remove_absolute(f)
	_escribir_cfg()
	inst._ir_a_quien()
	inst._son.oidos.clear()
	await _cuadros(2)
	_ok(inst._num.dame("sonido", "mesa_cripta", true) == false and not inst._son.bucle_suena("aire_sala_bucle"),
		"(24) de vuelta en la portada con BASE: el fichero dice mesa_cripta = false y el aire calla")
	# --- (28) LA MESA DE CRIPTA DE SERIE Y EL AIRE AL FINAL (tarde del 17-dic). Lo que de
	# serie no miraba ninguna comprobación: la primera bola callada, la bola nueva tras perder
	# una, y el aire con el cartel del final; y con `aire_calla_al_final`, una noche de verdad
	# hasta el cartel (el aire se funde y calla) y otra noche (vuelve). Las grabaciones del
	# bloque se borran al acabar.
	var csv_antes_28 := _csvs()
	await _de_serie_y_aire_final()
	for f in _csvs():
		if not (f in csv_antes_28):
			DirAccess.remove_absolute(f)
	_ok(_csvs() == csv_antes_28, "(28) las grabaciones del bloque se han borrado: quedan %s" % str(_csvs()))
	_escribir_cfg()
	inst._ir_a_quien()
	inst._son.oidos.clear()
	await _cuadros(2)

	# --- (29) LAS MEJORAS EN LA ESCENA DE VERDAD (tanda 3, 18-dic). Tres noches seguidas:
	# encendidas hasta que se apaga la vela, encendidas dejada con ESC, y apagadas. Las
	# grabaciones del bloque se borran al acabar.
	var csv_antes_29 := _csvs()
	await _mejoras_en_la_escena()
	for f in _csvs():
		if not (f in csv_antes_29):
			DirAccess.remove_absolute(f)
	_ok(_csvs() == csv_antes_29, "(29) las grabaciones del bloque se han borrado: quedan %s" % str(_csvs()))
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)

	# --- (25) LA GRABACIÓN DE SERIE, COMO ANOCHE. La última columna de cada renglón dice
	# si la campana grande sigue sonando (`prueba.gd`: la descarga de la mesa, mayor que 0).
	# Una noche cuya vela se consume justo tras un toque, con la campana aún sonando, deja
	# sus dos renglones del final (n_fin y tramo_fin) con un 1, como anoche: la descarga se
	# pone a 0 DESPUÉS de apuntarlos, no al apagarse la vela. La grabación se borra al acabar.
	var csv_antes_25 := _csvs()
	var juega25 := await _noche_bien()
	var sale25 := -1.0
	if juega25:
		sale25 = await _lanzar_a_tope()
	var r25 := inst._reglas
	var ruta25 := inst._grab.ruta
	if not r25.encendida:
		r25._encender()
	inst.mesa.descarga_restante = r25.sonando_tiempo
	r25.vela = 0.05
	for _i in 120:
		await _cuadro()
		if inst._estado == Prueba.Estado.FIN:
			break
	var filas25: Array[PackedStringArray] = _leer_csv(ruta25)["filas"]
	var nf25 := _fila(filas25, "n_fin")
	var tf25 := _fila(filas25, "tramo_fin")
	_ok(juega25 and sale25 > 0.0 and inst._estado == Prueba.Estado.FIN and r25.terminada
		and nf25.size() == 7 and tf25.size() == 7 and tf25[3] == "vela" and nf25[6] == "1" and tf25[6] == "1",
		"(25) la vela se consume con la campana sonando: n_fin y tramo_fin acaban en 1, como anoche (jugó %s, salió %.2f, estado %s): n_fin %s, tramo_fin %s" % [
		str(juega25), sale25, str(Prueba.Estado.find_key(inst._estado)), str(nf25), str(tf25)])
	_ok(inst.mesa.descarga_restante == 0.0,
		"(25) y en el cartel la campana grande no se queda volteando: se esperaba descarga 0 y quedó %.2f" % inst.mesa.descarga_restante)
	# Se deja la sesión (cierra el fichero, como ESC en el cartel) para poder borrarlo.
	inst._cerrar_sesion()
	await _cuadros(2)
	for f in _csvs():
		if not (f in csv_antes_25):
			DirAccess.remove_absolute(f)
	_ok(_csvs() == csv_antes_25, "(25) la grabación del bloque se ha borrado: quedan %s" % str(_csvs()))
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)

	# --- (21) EL AVISO DEL FICHERO ESTROPEADO. Quien afina números cambia el
	# fichero con el juego abierto, y es fácil dejarlo mal escrito («subida = 1,35»,
	# con coma). El juego sigue con los últimos números buenos, pero tiene que
	# DECIRLO antes de empezar la noche: si no, se juega una noche entera creyendo
	# que se prueba el número nuevo. Todo con teclas de verdad. Va aquí, lejos de las
	# medidas de tiempo del (g), y sus grabaciones se borran al acabar (lo de abajo
	# cuenta las suyas). Los dos ficheros estropeados llevan además `[vela] inicial`
	# a 120 (el bueno, a 150): una noche que empiece con 120 de vela es que el número
	# del fichero estropeado ha entrado.
	var csv_antes_21 := _csvs()
	var roto1 := {"horas.subida": "1,35", "vela.inicial": "120.0"}
	var roto2 := {"vela.inicial": "120.0"}
	var arreglado := {"vela.inicial": "130.0"}
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	var en21 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en21 > 0 and inst._persona == "DANIEL",
		"(21) con el fichero bien, la D empieza la noche en 2 fotogramas: se esperaba JUGANDO como DANIEL y salió en %d fotogramas, estado %s, %s" % [
		en21, str(Prueba.Estado.find_key(inst._estado)), inst._persona])
	var ruta21 := inst._grab.ruta

	# (a) El cartel de fin, el fichero bien; se estropea; ENTER: se queda en el fin y
	# lo dice, con los párrafos de la noche intactos y sin abrir otra grabación.
	# La vela se apaga justo tras un toque (la campana grande aún voltea): en el cartel
	# la mesa ya no avanza, y la descarga tiene que quedar a 0 para que pare sola.
	# Y el chorro de «la vela gana» que esperaba su medio segundo no suena después.
	inst.mesa.descarga_restante = inst._reglas.sonando_tiempo
	var cripta_21: bool = inst._son.cripta
	inst._son.cripta = true
	inst._son.chorro(10.0)
	var chorro_21: String = inst._son.chorro_pendiente()
	var oidos_21: int = inst._son.oidos.size()
	var fin_a := await _fin_admitido()
	await _segundos(0.6)
	var chorros_21 := 0
	for i in range(oidos_21, inst._son.oidos.size()):
		if str(inst._son.oidos[i]).begins_with("chorro_"):
			chorros_21 += 1
	inst._son.cripta = cripta_21
	_ok(inst.mesa.descarga_restante == 0.0,
		"(21)(a) con la vela apagada justo tras un toque, la campana grande no se queda volteando: se esperaba descarga 0 y quedó %.2f" % inst.mesa.descarga_restante)
	_ok(chorro_21 == "chorro_mediano" and chorros_21 == 0,
		"(21)(a) con la vela apagada antes de su medio segundo, el chorro no suena: pendiente «%s», sonaron %d" % [chorro_21, chorros_21])
	var titulo21 := inst._vista._titulo
	var par21 := _parrafos().duplicate()
	_ok(fin_a and not _hay_parrafo(SE_JUEGA_CON_BUENOS) and inst._vista._pie == "",
		"(21)(a) con el fichero bien, el cartel de fin sale sin error y sin pie, con las teclas admitidas: salió %s" % _foto_cartel())
	_escribir_cfg(roto1)
	var n21 := _csvs().size()
	await _pulsar(KEY_ENTER)
	await _cuadros(5)
	var err1: String = inst._error_cfg
	_dato("(21) el error de «subida = 1,35»: «%s»" % err1)
	_ok(err1 != "", "(21)(a) «subida = 1,35» es un error del fichero: se esperaba un error y salió «%s»" % err1)
	_ok(_sigue_en_el_fin(),
		"(21)(a) fichero estropeado y ENTER: se esperaba seguir en el cartel de fin (FIN, cartel, _fin_cartel cierto, _fin_corre falso) y salió %s" % _foto_cartel())
	_ok(inst._vista._titulo == titulo21 and _parrafos().size() == par21.size() + 1
		and _parrafos().slice(0, par21.size()) == par21,
		"(21)(a) el mismo título y los mismos párrafos de la noche, con uno más al final: se esperaba «%s» %s + 1 y salió «%s» %s" % [
		titulo21, str(par21), inst._vista._titulo, str(_parrafos())])
	_ok(_veces_en_cartel(err1) == 1 and _ultimo_parrafo() == ERROR_BUENOS % err1,
		"(21)(a) el error sale UNA vez, en su párrafo del final («%s»): salió %d veces y el último párrafo es «%s»" % [
		SE_JUEGA_CON_BUENOS, _veces_en_cartel(err1), _ultimo_parrafo()])
	_ok(inst._vista._pie == PIE_FIN_ERROR, "(21)(a) el pie dice qué hacer: se esperaba «%s» y salió «%s»" % [
		PIE_FIN_ERROR, inst._vista._pie])
	_ok(_opcion("ENTER") == "OTRA NOCHE" and _opcion("ESC") == "PORTADA" and inst._vista._opciones.size() == 2,
		"(21)(a) las opciones siguen siendo ENTER · OTRA NOCHE y ESC · PORTADA: salió %s" % str(inst._vista._opciones))
	_ok(_csvs().size() == n21 and inst._grab.abierta() and inst._grab.ruta == ruta21,
		"(21)(a) no se abre otra grabación: se esperaban %d .csv y la grabación abierta en %s; salieron %d, abierta %s, en %s" % [
		n21, ruta21, _csvs().size(), str(inst._grab.abierta()), inst._grab.ruta])
	await _capturar("aviso_fin")

	# (c) Retenido, el fichero pasa a tener OTRO error: ENTER se queda otra vez, con
	# el nuevo y sin el viejo (nunca dos párrafos de error). Antes, la espera del
	# cartel que acaba de retener, sin pulsar: si no, esta ENTER se tragaría.
	_escribir_cfg(roto2, "vela.baja")
	await _pasar_la_espera()
	await _pulsar(KEY_ENTER)
	await _cuadros(5)
	var err2: String = inst._error_cfg
	_dato("(21) el error de sin «baja»: «%s»" % err2)
	_ok(err2 != "" and err2 != err1 and err1.find(err2) < 0 and err2.find(err1) < 0,
		"(21)(c) el segundo fichero tiene otro error: se esperaba uno distinto de «%s» y salió «%s»" % [err1, err2])
	_ok(_sigue_en_el_fin() and inst._vista._pie == PIE_FIN_ERROR,
		"(21)(c) retenido, otro error y ENTER: se esperaba seguir en el cartel de fin, con su pie, y salió %s" % _foto_cartel())
	_ok(_veces_en_cartel(err2) == 1 and _veces_en_cartel(err1) == 0 and _veces_en_cartel(SE_JUEGA_CON_BUENOS) == 1
		and _parrafos().size() == par21.size() + 1,
		"(21)(c) el error nuevo sale una vez y el viejo ninguna: nuevo %d, viejo %d, párrafos de error %d, párrafos %d (y eran %d + 1)" % [
		_veces_en_cartel(err2), _veces_en_cartel(err1), _veces_en_cartel(SE_JUEGA_CON_BUENOS), _parrafos().size(), par21.size()])
	_ok(_csvs().size() == n21 and inst._grab.ruta == ruta21,
		"(21)(c) y sigue sin abrir otra grabación (%d .csv, y eran %d; %s)" % [_csvs().size(), n21, inst._grab.ruta])
	# (c2) Retener por OTRO error también abre la espera: la ENTER que llega enseguida
	# se traga (si no, el error nuevo habría estado unos fotogramas en pantalla).
	await _pulsar(KEY_ENTER)
	await _cuadros(2)
	_ok(_sigue_en_el_fin() and _veces_en_cartel(err2) == 1 and _veces_en_cartel(SE_JUEGA_CON_BUENOS) == 1
		and inst._vista._pie == PIE_FIN_ERROR and _csvs().size() == n21 and inst._grab.ruta == ruta21,
		"(21)(c2) retenido por otro error, y ENTER enseguida: se esperaba que se tragara (el cartel de fin con «%s» una vez y su pie, %d .csv, en %s), y salió %s, %d .csv, en %s" % [
		err2, n21, ruta21, _foto_cartel(), _csvs().size(), inst._grab.ruta])

	# (b) ENTER otra vez con el fichero igual de mal: el error ya se ha leído, así
	# que empieza, en el mismo fichero y con los números de ANTES (pasada la espera).
	await _pasar_la_espera()
	var en_b := await _pulsar_y_jugar(KEY_ENTER, 6)
	_ok(en_b > 0, "(21)(b) ENTER otra vez con el fichero igual de mal: se esperaba JUGANDO en 6 fotogramas como mucho y salió %s" % _foto_cartel())
	_ok(inst._grab.ruta == ruta21 and _csvs().size() == n21,
		"(21)(b) en el MISMO fichero de grabación: se esperaba %s (%d .csv) y salió %s (%d)" % [ruta21, n21, inst._grab.ruta, _csvs().size()])
	_ok(is_equal_approx(r.vela, 150.0),
		"(21)(b) con los números de ANTES: se esperaba la vela a 150 (y no a 120, la del fichero estropeado) y salió %.1f" % r.vela)

	# (f) Esa noche, empezada a sabiendas, acaba con el error dicho desde el principio:
	# sin pie, y ENTER empieza a la primera.
	var fin_f := await _fin_admitido()
	_ok(fin_f and _veces_en_cartel(err2) == 1 and _veces_en_cartel(SE_JUEGA_CON_BUENOS) == 1 and inst._vista._pie == "",
		"(21)(f) la noche empezada con el fichero mal acaba con su error en un párrafo, una vez y sin pie: salió %s" % _foto_cartel())
	var en_f := await _pulsar_y_jugar(KEY_ENTER, 6)
	_ok(en_f > 0 and inst._grab.ruta == ruta21,
		"(21)(f) ahí ENTER empieza la noche a la primera, en el mismo fichero: se esperaba JUGANDO y salió en %d fotogramas, %s, en %s" % [
		en_f, str(Prueba.Estado.find_key(inst._estado)), inst._grab.ruta])

	# (c) El cartel que nació con un error, y ahora el fichero tiene otro: se queda,
	# con el nuevo en lugar del viejo. Después (d) se arregla con un número cambiado:
	# ENTER empieza, en fichero nuevo, y el número nuevo manda.
	var fin_c := await _fin_admitido()
	_escribir_cfg(roto1)
	await _pulsar(KEY_ENTER)
	await _cuadros(5)
	_ok(fin_c and _sigue_en_el_fin() and _veces_en_cartel(err1) == 1 and _veces_en_cartel(err2) == 0
		and _veces_en_cartel(SE_JUEGA_CON_BUENOS) == 1 and inst._vista._pie == PIE_FIN_ERROR,
		"(21)(c) el cartel que nació con un error y ahora hay otro: se esperaba seguir en el fin con el nuevo una vez, el viejo ninguna y el pie, y salió %s" % _foto_cartel())
	_escribir_cfg(arreglado)
	await _pasar_la_espera()
	var en_d := await _pulsar_y_jugar(KEY_ENTER, 6)
	var ruta_d := inst._grab.ruta
	_ok(en_d > 0, "(21)(d) retenido, el fichero arreglado y ENTER: se esperaba JUGANDO y salió %s" % _foto_cartel())
	_ok(ruta_d != ruta21 and _csvs().size() == n21 + 1,
		"(21)(d) con otros números, en fichero nuevo: se esperaba otra ruta que %s y %d .csv, y salió %s y %d" % [
		ruta21, n21 + 1, ruta_d, _csvs().size()])
	_ok(is_equal_approx(r.vela, 130.0) and inst._error_cfg == "",
		"(21)(d) y el número nuevo manda: se esperaba la vela a 130 y sin error, y salió %.1f y «%s»" % [r.vela, inst._error_cfg])

	# (e) Un cartel de fin sin error después de otro retenido con el MISMO error que
	# ahora: el cartel de esta noche no lo enseña, así que retiene otra vez (si el
	# cartel no apuntara lo que dice, se creería ya dicho). Se deja pasar su espera sin
	# pulsar, así que el error ya está LEÍDO cuando llega ESC: la portada lo enseña una
	# vez y la D empieza a la primera (con la espera a medias, la portada la heredaría
	# y esa D se tragaría: eso es el (r) y el (z)).
	var fin_e := await _fin_admitido()
	_escribir_cfg(roto1)
	await _pulsar(KEY_ENTER)
	await _cuadros(5)
	_ok(fin_e and _sigue_en_el_fin() and _veces_en_cartel(err1) == 1 and inst._vista._pie == PIE_FIN_ERROR,
		"(21)(e) un cartel de fin sin error, el fichero con el mismo error que dijo el de antes, y ENTER: se esperaba retener otra vez y salió %s" % _foto_cartel())
	await _pasar_la_espera()
	await _pulsar(KEY_ESCAPE)
	await _cuadros(3)
	_ok(inst._estado == Prueba.Estado.QUIEN and inst._vista._titulo == "UNA NOCHE" and _veces_en_cartel(err1) == 1
		and _hay_parrafo(SE_JUEGA_CON_BUENOS) and inst._vista._pie == UnaNoche.PIE_ERROR,
		"(21)(e) retenido y ESC: se esperaba la portada con el error una vez y su pie, y salió %s" % _foto_cartel())
	var en_e := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_e > 0 and is_equal_approx(r.vela, 130.0),
		"(21)(e) la portada que ya enseña el error al llegar: se esperaba que la D empezara a la primera con los números de antes (vela 130), y salió en %d fotogramas, vela %.1f, %s" % [
		en_e, r.vela, _foto_cartel()])
	await _a_la_portada()

	# (g) La portada pintada con el fichero bien; se estropea; D: no empieza, y la
	# portada lo dice, sin abrir ningún .csv. (h) D otra vez: empieza, como DANIEL y
	# con los números de antes.
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	_ok(inst._estado == Prueba.Estado.QUIEN and not _hay_parrafo("error") and inst._vista._pie != UnaNoche.PIE_ERROR,
		"(21)(g) la portada con el fichero bien, sin error: salió %s" % _foto_cartel())
	_escribir_cfg(roto1)
	var n_g := _csvs().size()
	await _pulsar(KEY_D)
	await _cuadros(5)
	_ok(inst._estado == Prueba.Estado.QUIEN and inst._vista.hay_cartel() and inst._vista._titulo == "UNA NOCHE",
		"(21)(g) fichero estropeado con la portada pintada, y D: se esperaba seguir en la portada y salió %s" % _foto_cartel())
	_ok(_hay_parrafo(SE_JUEGA_CON_BUENOS) and _veces_en_cartel(err1) == 1 and inst._vista._pie == UnaNoche.PIE_ERROR,
		"(21)(g) la portada dice «%s», el error una vez y el pie «%s»: salió %d veces, %s" % [
		SE_JUEGA_CON_BUENOS, UnaNoche.PIE_ERROR, _veces_en_cartel(err1), _foto_cartel()])
	_ok(_csvs().size() == n_g, "(21)(g) y no se abre ningún .csv: se esperaban %d y hay %d" % [n_g, _csvs().size()])
	await _capturar("aviso_portada")
	await _pasar_la_espera()
	var en_h := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_h > 0 and inst._persona == "DANIEL" and is_equal_approx(r.vela, 150.0),
		"(21)(h) D otra vez, con el error ya leído: se esperaba JUGANDO en 2 fotogramas como DANIEL y con la vela a 150 (no 120), y salió en %d, %s, vela %.1f" % [
		en_h, inst._persona, r.vela])
	await _a_la_portada()

	# (i) La portada; se estropea; ENTER (retiene); se arregla con un número cambiado;
	# D: empieza, con el número nuevo.
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	_escribir_cfg(roto2, "vela.baja")
	await _pulsar(KEY_ENTER)
	await _cuadros(5)
	_ok(inst._estado == Prueba.Estado.QUIEN and _veces_en_cartel(err2) == 1 and inst._vista._pie == UnaNoche.PIE_ERROR,
		"(21)(i) fichero estropeado con la portada pintada, y ENTER: se esperaba seguir en la portada enseñando el error, y salió %s" % _foto_cartel())
	_escribir_cfg(arreglado)
	await _pasar_la_espera()
	var en_i := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_i > 0 and is_equal_approx(r.vela, 130.0),
		"(21)(i) arreglado con un número cambiado, y D: se esperaba JUGANDO con la vela a 130, y salió en %d fotogramas, vela %.1f" % [
		en_i, r.vela])
	await _a_la_portada()

	# (n)–(w) DOS PULSACIONES SEGUIDAS NO SE SALTAN EL AVISO. Las teclas del cartel de
	# fin no se admiten hasta pasada su espera, así que quien quiere otra noche aporrea
	# ENTER: si la segunda pulsación empezara, el error habría estado en pantalla un
	# fotograma y se jugaría la noche entera con los números viejos. El cartel que
	# acaba de retener (el de fin o la portada) se traga las teclas de empezar hasta
	# que pasa `[fin] espera` sin pulsar ninguna, y cada una que se traga vuelve a abrir
	# la espera entera. ESC y las teclas de mirar no esperan ni la reabren.
	var esp := _fotos_espera()
	_dato("(21) [fin] espera: %.2f s, %d fotogramas" % [float(inst._fin_espera), esp])

	# (n) Cartel de fin con el fichero bien; se estropea; ENTER (retiene) y ENTER otra
	# vez en el fotograma siguiente: sigue retenido, igual que tras la primera.
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	await _pulsar_y_jugar(KEY_D, 2)
	var ruta_n := inst._grab.ruta
	var fin_n := await _fin_admitido()
	var titulo_n := inst._vista._titulo
	var par_n := _parrafos().duplicate()
	_escribir_cfg(roto1)
	var n_n := _csvs().size()
	await _pulsar(KEY_ENTER)
	await _pulsar(KEY_ENTER)
	await _cuadros(3)
	_ok(fin_n and _sigue_en_el_fin() and inst._vista._titulo == titulo_n
		and _parrafos().size() == par_n.size() + 1 and _parrafos().slice(0, par_n.size()) == par_n,
		"(21)(n) ENTER y otra ENTER en el fotograma siguiente: se esperaba seguir en el cartel de fin retenido (FIN, cartel, _fin_cartel cierto, _fin_corre falso), «%s» con %s y el error detrás, y salió %s" % [
		titulo_n, str(par_n), _foto_cartel()])
	_ok(_veces_en_cartel(err1) == 1 and _ultimo_parrafo() == ERROR_BUENOS % err1 and inst._vista._pie == PIE_FIN_ERROR,
		"(21)(n) tras la segunda ENTER, el error UNA vez en su párrafo del final y el pie «%s»: salió %d veces, último párrafo «%s», pie «%s»" % [
		PIE_FIN_ERROR, _veces_en_cartel(err1), _ultimo_parrafo(), inst._vista._pie])
	_ok(_csvs().size() == n_n and inst._grab.abierta() and inst._grab.ruta == ruta_n,
		"(21)(n) y la segunda ENTER no abre ni cambia la grabación: se esperaban %d .csv y la grabación abierta en %s; salieron %d, abierta %s, en %s" % [
		n_n, ruta_n, _csvs().size(), str(inst._grab.abierta()), inst._grab.ruta])

	# (o) APORREAR: ENTER cada 10 fotogramas durante más del doble de la espera. Cada
	# pulsación llega antes de que se acabe la espera abierta por la anterior: sigue
	# retenido todo el rato (una espera que no se reabriera dejaría pasar la tercera o
	# la cuarta).
	var golpes_o := int(ceil(2.5 * float(esp) / 10.0)) + 1
	var fuera_o := 0
	var foto_o := ""
	for _g in golpes_o:
		await _pulsar(KEY_ENTER)
		for j in 10:
			if j > 0:
				await _cuadro()
			if not _sigue_en_el_fin():
				fuera_o += 1
				if foto_o == "":
					foto_o = _foto_cartel()
	_ok(fuera_o == 0 and _veces_en_cartel(err1) == 1 and inst._vista._pie == PIE_FIN_ERROR
		and _csvs().size() == n_n and inst._grab.ruta == ruta_n,
		"(21)(o) %d ENTER, una cada 10 fotogramas (%d fotogramas, y la espera es de %d): se esperaba seguir retenido todo el rato, con el error una vez, el pie y la misma grabación, y salieron %d fotogramas fuera (el primero: %s); ahora %s, %d .csv (eran %d), en %s" % [
		golpes_o, golpes_o * 10, esp, fuera_o, foto_o, _foto_cartel(), _csvs().size(), n_n, inst._grab.ruta])

	# (p) NADA ES NADA: dentro de la espera se arregla el fichero, con un número
	# cambiado, y ENTER. Si se releyera, empezaría con el número nuevo: no empieza, y el
	# cartel y el error leído siguen siendo los de antes. Pasada la espera sin pulsar,
	# ENTER empieza con el número nuevo, en fichero nuevo.
	_escribir_cfg(arreglado)
	await _pulsar(KEY_ENTER)
	await _cuadros(2)
	_ok(_sigue_en_el_fin() and _veces_en_cartel(err1) == 1 and inst._vista._pie == PIE_FIN_ERROR
		and inst._error_cfg == err1 and _csvs().size() == n_n and inst._grab.ruta == ruta_n,
		"(21)(p) el fichero arreglado y ENTER dentro de la espera: se esperaba que no hiciera nada (el cartel retenido con «%s» una vez y su pie, el error leído el mismo, %d .csv, en %s) y salió %s; error leído «%s», %d .csv, en %s" % [
		err1, n_n, ruta_n, _foto_cartel(), inst._error_cfg, _csvs().size(), inst._grab.ruta])
	await _pasar_la_espera()
	var en_p := await _pulsar_y_jugar(KEY_ENTER, 6)
	_ok(en_p > 0 and is_equal_approx(r.vela, 130.0) and inst._error_cfg == ""
		and inst._grab.ruta != ruta_n and _csvs().size() == n_n + 1,
		"(21)(p) pasada la espera sin pulsar, ENTER: se esperaba JUGANDO con la vela a 130 (el número nuevo), sin error y en fichero nuevo (%d .csv, otro que %s), y salió en %d fotogramas, vela %.1f, error «%s», %d .csv, en %s" % [
		n_n + 1, ruta_n, en_p, r.vela, inst._error_cfg, _csvs().size(), inst._grab.ruta])
	await _a_la_portada()

	# (q) Retenido, se deja pasar la espera sin pulsar y ENTER: empieza en pocos
	# fotogramas, con los números de ANTES y en la misma grabación.
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	await _pulsar_y_jugar(KEY_D, 2)
	var ruta_q := inst._grab.ruta
	var fin_q := await _fin_admitido()
	_escribir_cfg(roto1)
	var n_q := _csvs().size()
	await _pulsar(KEY_ENTER)
	await _cuadros(2)
	var retiene_q := _sigue_en_el_fin() and inst._vista._pie == PIE_FIN_ERROR
	await _pasar_la_espera()
	var en_q := await _pulsar_y_jugar(KEY_ENTER, 6)
	_ok(fin_q and retiene_q and en_q > 0 and is_equal_approx(r.vela, 150.0)
		and inst._grab.ruta == ruta_q and _csvs().size() == n_q,
		"(21)(q) retenido (%s), la espera sin pulsar y ENTER: se esperaba JUGANDO en 6 fotogramas como mucho, con la vela a 150 (la de antes) y en la misma grabación (%s, %d .csv), y salió en %d fotogramas, vela %.1f, en %s (%d .csv), %s" % [
		str(retiene_q), ruta_q, n_q, en_q, r.vela, inst._grab.ruta, _csvs().size(), _foto_cartel()])
	await _a_la_portada()

	# (r) ESC dentro de la espera, justo después de una ENTER tragada: la portada, al
	# momento, con el error una vez. Pero el error lleva unos fotogramas a la vista, no
	# su espera entera: la portada se lleva la espera que corría en el cartel de fin, y
	# la D que llega enseguida se traga. Pasada la espera sin pulsar, la D empieza.
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	await _pulsar_y_jugar(KEY_D, 2)
	var fin_r := await _fin_admitido()
	_escribir_cfg(roto1)
	await _pulsar(KEY_ENTER)
	await _pulsar(KEY_ENTER)
	var tragada_r := _sigue_en_el_fin() and inst._vista._pie == PIE_FIN_ERROR
	await _pulsar(KEY_ESCAPE)
	await _cuadros(1)
	_ok(fin_r and tragada_r and inst._estado == Prueba.Estado.QUIEN and inst._vista._titulo == "UNA NOCHE"
		and _veces_en_cartel(err1) == 1 and _hay_parrafo(SE_JUEGA_CON_BUENOS) and inst._vista._pie == UnaNoche.PIE_ERROR,
		"(21)(r) retenido, ENTER tragada y ESC en el fotograma siguiente: se esperaba la portada al momento, con el error una vez y su pie, y salió %s (la ENTER tragada dejó el cartel retenido: %s)" % [
		_foto_cartel(), str(tragada_r)])
	var n_r := _csvs().size()
	await _pulsar(KEY_D)
	await _cuadros(2)
	_ok(_portada_con(err1) and _csvs().size() == n_r,
		"(21)(r) la portada a la que se llega con ESC dentro de la espera la hereda: se esperaba que la D del fotograma siguiente se tragara (la portada con «%s» una vez y el pie «%s», %d .csv), y salió %s, %d .csv" % [
		err1, UnaNoche.PIE_ERROR, n_r, _foto_cartel(), _csvs().size()])
	await _pasar_la_espera()
	var en_r := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_r > 0 and inst._persona == "DANIEL" and is_equal_approx(r.vela, 150.0),
		"(21)(r) pasada la espera sin pulsar, la D: se esperaba JUGANDO en 2 fotogramas como DANIEL con la vela a 150 (la de antes), y salió en %d fotogramas, %s, vela %.1f, %s" % [
		en_r, inst._persona, r.vela, _foto_cartel()])
	await _a_la_portada()

	# (s) La portada pintada con el fichero bien; se estropea; D (retiene) y D en el
	# fotograma siguiente: sigue en la portada, que lo dice una vez, sin ningún .csv.
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	_escribir_cfg(roto1)
	var n_s := _csvs().size()
	await _pulsar(KEY_D)
	await _pulsar(KEY_D)
	await _cuadros(3)
	_ok(inst._estado == Prueba.Estado.QUIEN and inst._vista._titulo == "UNA NOCHE" and _veces_en_cartel(err1) == 1
		and _hay_parrafo(SE_JUEGA_CON_BUENOS) and inst._vista._pie == UnaNoche.PIE_ERROR and _csvs().size() == n_s,
		"(21)(s) la portada; fichero estropeado; D y otra D en el fotograma siguiente: se esperaba seguir en la portada con el error una vez, el pie «%s» y %d .csv, y salió %s, error %d veces, %d .csv" % [
		UnaNoche.PIE_ERROR, n_s, _foto_cartel(), _veces_en_cartel(err1), _csvs().size()])

	# (t) F, O y ENTER dentro de la espera, cada media espera: cualquier tecla de
	# empezar se traga y reabre la espera (sin reabrir, la ENTER ya pasaría de ella).
	var paso_t := maxi(esp / 2, 1)
	var fuera_t := 0
	var foto_t := ""
	for k: Key in [KEY_F, KEY_O, KEY_ENTER]:
		await _pulsar(k)
		# Tras la ENTER se mira hasta poco antes de que se acabe su espera (la C del
		# (u) va justo ahí).
		var mira := paso_t if k != KEY_ENTER else esp - 6
		for j in mira:
			if j > 0:
				await _cuadro()
			if inst._estado != Prueba.Estado.QUIEN or _veces_en_cartel(err1) != 1 or inst._vista._pie != UnaNoche.PIE_ERROR:
				fuera_t += 1
				if foto_t == "":
					foto_t = _foto_cartel()
	_ok(fuera_t == 0 and _csvs().size() == n_s,
		"(21)(t) F, O y ENTER, una cada %d fotogramas (la espera es de %d): se esperaba seguir en la portada con el error y su pie todo el rato, sin .csv nuevo, y salieron %d fotogramas fuera (el primero: %s), %d .csv (eran %d)" % [
		paso_t, esp, fuera_t, foto_t, _csvs().size(), n_s])

	# (u) Una tecla de mirar dentro de la espera hace lo suyo (la C cambia de vista) y
	# NO la reabre: la D que llega 7 fotogramas después de la C, y pasada la espera de
	# la ENTER, empieza. (v) Y empieza como DANIEL, con los números de antes.
	var vista_u := _nombre_vista()
	await _pulsar(KEY_C)
	await _cuadros(1)
	var vista_u2 := _nombre_vista()
	_ok(inst._estado == Prueba.Estado.QUIEN and vista_u2 != vista_u,
		"(21)(u) la C dentro de la espera de la portada cambia de vista: se esperaba otra que %s y salió %s, %s" % [
		vista_u, vista_u2, _foto_cartel()])
	await _cuadros(5)
	var en_u := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_u > 0,
		"(21)(u) la C no reabre la espera: la D, a 7 fotogramas de la C y a %d de la ENTER (la espera es de %d), se esperaba que empezara en 2 fotogramas y salió en %d, %s" % [
		esp + 1, esp, en_u, _foto_cartel()])
	_ok(en_u > 0 and inst._persona == "DANIEL" and is_equal_approx(r.vela, 150.0) and _csvs().size() == n_s + 1,
		"(21)(v) pasada la espera, la D: se esperaba JUGANDO como DANIEL, con la vela a 150 (la de antes) y un .csv nuevo (%d), y salió en %d fotogramas, %s, vela %.1f, %d .csv" % [
		n_s + 1, en_u, inst._persona, r.vela, _csvs().size()])
	await _a_la_portada()

	# (x)–(z), (i2), (o2), (j1)–(j3): LA PORTADA QUE AVISA AL LLEGAR TAMBIÉN ESPERA. El
	# cartel de fin no relee el fichero: si se estropea durante la noche, sale sin el
	# error. ESC y la tecla de quien juega, seguidas (lo que se hace para cambiar de
	# persona), empezaban la noche con el error un fotograma en pantalla. La regla:
	# con manos, ninguna noche empieza con los números de antes si el error que tiene
	# ahora el fichero no ha estado a la vista, sin interrupción, su espera entera sin
	# que se pulse ninguna tecla de empezar.
	#
	# (x) DESDE EL FIN. Cartel de fin sin error; se estropea; ESC: la portada con el
	# error y su pie. La D del fotograma siguiente se traga.
	var bien_x := await _noche_bien()
	var fin_x := await _fin_admitido()
	var sin_error_x := fin_x and not _hay_parrafo(SE_JUEGA_CON_BUENOS) and inst._vista._pie == ""
	_escribir_cfg(roto1)
	var n_x := _csvs().size()
	await _pulsar(KEY_ESCAPE)
	_ok(bien_x and sin_error_x and _portada_con(err1),
		"(21)(x) cartel de fin sin error ni pie (%s), el fichero se estropea y ESC: se esperaba la portada con «%s» una vez y el pie «%s», y salió %s" % [
		str(sin_error_x), err1, UnaNoche.PIE_ERROR, _foto_cartel()])
	await _pulsar(KEY_D)
	await _cuadros(2)
	_ok(_portada_con(err1) and _csvs().size() == n_x,
		"(21)(x) ESC y la D en el fotograma siguiente: se esperaba que la D se tragara (la portada igual, con el error una vez y su pie, y %d .csv), y salió %s, %d .csv" % [
		n_x, _foto_cartel(), _csvs().size()])
	# APORREAR: D, F y ENTER, una cada 10 fotogramas, durante más del doble de la
	# espera: cada una llega antes de que se acabe la que abrió la anterior.
	var golpes_x := int(ceil(2.5 * float(esp) / 10.0)) + 1
	var teclas_x: Array[Key] = [KEY_D, KEY_F, KEY_ENTER]
	var fuera_x := 0
	var foto_x := ""
	for g in golpes_x:
		await _pulsar(teclas_x[g % teclas_x.size()])
		for j in 10:
			if j > 0:
				await _cuadro()
			if not _portada_con(err1):
				fuera_x += 1
				if foto_x == "":
					foto_x = _foto_cartel()
	_ok(fuera_x == 0 and _csvs().size() == n_x,
		"(21)(x) %d pulsaciones de D, F y ENTER, una cada 10 fotogramas (%d fotogramas, y la espera es de %d): se esperaba seguir en la portada con el error y su pie todo el rato, sin .csv nuevo, y salieron %d fotogramas fuera (el primero: %s), %d .csv (eran %d)" % [
		golpes_x, golpes_x * 10, esp, fuera_x, foto_x, _csvs().size(), n_x])
	# NADA ES NADA: dentro de la espera se arregla el fichero con un número cambiado, y
	# D. Si se releyera, empezaría con el número nuevo: no empieza, y el error leído es
	# el de antes. Pasada la espera sin pulsar, la D empieza con el número nuevo.
	_escribir_cfg(arreglado)
	await _pulsar(KEY_D)
	await _cuadros(2)
	_ok(_portada_con(err1) and inst._error_cfg == err1 and _csvs().size() == n_x,
		"(21)(x) el fichero arreglado y D dentro de la espera: se esperaba que no hiciera nada (la portada con «%s» una vez y su pie, el error leído el mismo, %d .csv), y salió %s; error leído «%s», %d .csv" % [
		err1, n_x, _foto_cartel(), inst._error_cfg, _csvs().size()])
	await _pasar_la_espera()
	var en_x := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_x > 0 and inst._persona == "DANIEL" and is_equal_approx(r.vela, 130.0) and inst._error_cfg == ""
		and _csvs().size() == n_x + 1,
		"(21)(x) pasada la espera sin pulsar, la D: se esperaba JUGANDO en 2 fotogramas como DANIEL, con la vela a 130 (el número nuevo), sin error y con un .csv nuevo (%d), y salió en %d fotogramas, %s, vela %.1f, error «%s», %d .csv" % [
		n_x + 1, en_x, inst._persona, r.vela, inst._error_cfg, _csvs().size()])
	await _a_la_portada()
	# (x2) Y sin aporrear: fin sin error, se estropea, ESC, la espera sin pulsar y D:
	# empieza en 2 fotogramas como DANIEL, con los números de ANTES.
	var bien_x2 := await _noche_bien()
	var fin_x2 := await _fin_admitido()
	_escribir_cfg(roto1)
	await _pulsar(KEY_ESCAPE)
	var aviso_x2 := _portada_con(err1)
	await _pasar_la_espera()
	var en_x2 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(bien_x2 and fin_x2 and aviso_x2 and en_x2 > 0 and inst._persona == "DANIEL" and is_equal_approx(r.vela, 150.0),
		"(21)(x2) fin sin error, se estropea, ESC (la portada lo enseña: %s), la espera sin pulsar y D: se esperaba JUGANDO en 2 fotogramas como DANIEL con la vela a 150 (no 120), y salió en %d fotogramas, %s, vela %.1f, %s" % [
		str(aviso_x2), en_x2, inst._persona, r.vela, _foto_cartel()])
	await _a_la_portada()

	# (y) DESDE LA PAUSA. Una noche con el fichero bien; se estropea; ESC (la pausa) y
	# ESC (dejar la noche): la portada con el error y su pie; la D del fotograma
	# siguiente se traga; pasada la espera, la D empieza con los números de antes.
	var bien_y := await _noche_bien()
	_escribir_cfg(roto1)
	var n_y := _csvs().size()
	await _pulsar(KEY_ESCAPE)
	var pausa_y := inst._estado == Prueba.Estado.PAUSA
	await _pulsar(KEY_ESCAPE)
	_ok(bien_y and pausa_y and _portada_con(err1),
		"(21)(y) jugando con el fichero bien, se estropea, ESC (la pausa: %s) y ESC: se esperaba la portada con «%s» una vez y el pie «%s», y salió %s" % [
		str(pausa_y), err1, UnaNoche.PIE_ERROR, _foto_cartel()])
	await _pulsar(KEY_D)
	await _cuadros(2)
	_ok(_portada_con(err1) and _csvs().size() == n_y,
		"(21)(y) dejar la noche y la D en el fotograma siguiente: se esperaba que se tragara (la portada igual y %d .csv), y salió %s, %d .csv" % [
		n_y, _foto_cartel(), _csvs().size()])
	await _pasar_la_espera()
	var en_y := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_y > 0 and inst._persona == "DANIEL" and is_equal_approx(r.vela, 150.0) and _csvs().size() == n_y + 1,
		"(21)(y) pasada la espera sin pulsar, la D: se esperaba JUGANDO en 2 fotogramas como DANIEL, con la vela a 150 (la de antes) y un .csv nuevo (%d), y salió en %d fotogramas, %s, vela %.1f, %d .csv" % [
		n_y + 1, en_y, inst._persona, r.vela, _csvs().size()])
	await _a_la_portada()

	# (z) LA ESPERA SIGUE, NO SE REABRE. Cartel de fin retenido; dos tercios de la
	# espera sin pulsar; ESC; media espera sin pulsar (desde la retención ya ha pasado
	# más de la espera entera, pero desde ESC no): la D empieza, porque la espera siguió
	# corriendo en la portada y ESC, que no es tecla de empezar, no la reabrió.
	var antes_z := (esp * 2) / 3
	var despues_z := esp / 2
	var bien_z := await _noche_bien()
	var fin_z := await _fin_admitido()
	_escribir_cfg(roto1)
	await _pulsar(KEY_ENTER)
	var retiene_z := _sigue_en_el_fin() and inst._vista._pie == PIE_FIN_ERROR
	await _cuadros(antes_z - 1)
	await _pulsar(KEY_ESCAPE)
	var portada_z := _portada_con(err1)
	await _cuadros(despues_z - 1)
	var en_z := await _pulsar_y_jugar(KEY_D, 2)
	_ok(bien_z and fin_z and retiene_z and portada_z and en_z > 0 and inst._persona == "DANIEL"
		and is_equal_approx(r.vela, 150.0),
		"(21)(z) retenido (%s), ESC a %d fotogramas (la portada con el error: %s) y D a %d de ESC y %d de la retención (la espera es de %d): se esperaba JUGANDO en 2 fotogramas como DANIEL con la vela a 150, y salió en %d fotogramas, %s, vela %.1f, %s" % [
		str(retiene_z), antes_z, str(portada_z), despues_z, antes_z + despues_z, esp, en_z, inst._persona, r.vela, _foto_cartel()])
	await _a_la_portada()

	# (i2) La portada retiene por OTRO error (enseñaba uno, ya leído, y el fichero
	# tiene otro): también abre la espera, y la D del fotograma siguiente se traga.
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	_escribir_cfg(roto1)
	await _pulsar(KEY_D)
	var ret1_i2 := _portada_con(err1)
	await _pasar_la_espera()
	_escribir_cfg(roto2, "vela.baja")
	var n_i2 := _csvs().size()
	await _pulsar(KEY_D)
	var ret2_i2 := _portada_con(err2) and _veces_en_cartel(err1) == 0
	await _pulsar(KEY_D)
	await _cuadros(2)
	_ok(ret1_i2 and ret2_i2 and _portada_con(err2) and _veces_en_cartel(err1) == 0 and _csvs().size() == n_i2,
		"(21)(i2) la portada retiene por un error (%s), pasada la espera retiene por otro (%s), y D en el fotograma siguiente: se esperaba que se tragara (la portada con «%s» una vez, sin el viejo, y %d .csv), y salió %s, %d .csv" % [
		str(ret1_i2), str(ret2_i2), err2, n_i2, _foto_cartel(), _csvs().size()])
	await _pasar_la_espera()
	var en_i2 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_i2 > 0 and is_equal_approx(r.vela, 150.0),
		"(21)(i2) pasada esa espera, la D: se esperaba JUGANDO con la vela a 150, y salió en %d fotogramas, vela %.1f, %s" % [
		en_i2, r.vela, _foto_cartel()])
	await _a_la_portada()

	# (o2) EL BORDE, en un cartel de fin retenido. Los fotogramas se cuentan de
	# pulsación a pulsación (`_pulsar` ya gasta uno): una ENTER a `esp - 1` de la que
	# retuvo se traga, y otra a `esp` exactos de ESA empieza.
	var bien_o2 := await _noche_bien()
	var fin_o2 := await _fin_admitido()
	var ruta_o2 := inst._grab.ruta
	_escribir_cfg(roto1)
	var n_o2 := _csvs().size()
	await _pulsar(KEY_ENTER)
	var retiene_o2 := _sigue_en_el_fin() and inst._vista._pie == PIE_FIN_ERROR
	await _cuadros(esp - 2)
	await _pulsar(KEY_ENTER)
	await _cuadros(esp - 1)
	var tragada_o2 := _sigue_en_el_fin() and _veces_en_cartel(err1) == 1 and inst._vista._pie == PIE_FIN_ERROR \
		and _csvs().size() == n_o2 and inst._grab.ruta == ruta_o2
	_ok(bien_o2 and fin_o2 and retiene_o2 and tragada_o2,
		"(21)(o2) retenido (%s) y ENTER a %d fotogramas de la que retuvo (la espera es de %d): se esperaba que se tragara (sigue el cartel de fin con el error y su pie, %d .csv, en %s), y salió %s, %d .csv, en %s" % [
		str(retiene_o2), esp - 1, esp, n_o2, ruta_o2, _foto_cartel(), _csvs().size(), inst._grab.ruta])
	var en_o2 := await _pulsar_y_jugar(KEY_ENTER, 6)
	_ok(en_o2 > 0 and is_equal_approx(r.vela, 150.0) and inst._grab.ruta == ruta_o2 and _csvs().size() == n_o2,
		"(21)(o2) y otra ENTER a %d fotogramas exactos de la tragada: se esperaba JUGANDO con la vela a 150 en la misma grabación (%s), y salió en %d fotogramas, vela %.1f, en %s, %s" % [
		esp, ruta_o2, en_o2, r.vela, inst._grab.ruta, _foto_cartel()])
	await _a_la_portada()

	# (j1)–(j3) LO QUE NO SE FRENA: la portada a la que se llega con un error YA LEÍDO,
	# o sin error, empieza a la primera. (j1) El cartel de fin que NACIÓ con su párrafo
	# de error (la noche se empezó a sabiendas): ESC y D.
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	_escribir_cfg(roto1)
	await _pulsar(KEY_D)
	await _pasar_la_espera()
	var sabiendas_j := await _pulsar_y_jugar(KEY_D, 2) > 0
	var fin_j := await _fin_admitido()
	var nacio_j := fin_j and _veces_en_cartel(err1) == 1 and inst._vista._pie == ""
	await _pulsar(KEY_ESCAPE)
	var portada_j1 := _portada_con(err1)
	var en_j1 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(sabiendas_j and nacio_j and portada_j1 and en_j1 > 0 and is_equal_approx(r.vela, 150.0),
		"(21)(j1) el cartel de fin que nació con su error (%s), ESC (la portada con el error: %s) y D: se esperaba JUGANDO en 2 fotogramas con la vela a 150, y salió en %d fotogramas, vela %.1f, %s (la noche de antes, empezada a sabiendas: %s)" % [
		str(nacio_j), str(portada_j1), en_j1, r.vela, _foto_cartel(), str(sabiendas_j)])
	# (j2) Esa noche, empezada a sabiendas con ese mismo error, se deja desde la pausa
	# (ESC y ESC): la portada lo enseña y la D empieza a la primera.
	await _pulsar(KEY_ESCAPE)
	await _pulsar(KEY_ESCAPE)
	var portada_j2 := _portada_con(err1)
	var en_j2 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(portada_j2 and en_j2 > 0 and is_equal_approx(r.vela, 150.0),
		"(21)(j2) dejar desde la pausa una noche empezada a sabiendas con ese mismo error (la portada lo enseña: %s) y D: se esperaba JUGANDO en 2 fotogramas con la vela a 150, y salió en %d fotogramas, vela %.1f, %s" % [
		str(portada_j2), en_j2, r.vela, _foto_cartel()])
	await _a_la_portada()
	# (j3) Con el fichero bien: ESC desde el cartel de fin, la portada sin error y la D
	# empieza en 2 fotogramas.
	var bien_j3 := await _noche_bien()
	var fin_j3 := await _fin_admitido()
	await _pulsar(KEY_ESCAPE)
	var portada_j3 := inst._estado == Prueba.Estado.QUIEN and not _hay_parrafo("error") \
		and inst._vista._pie != UnaNoche.PIE_ERROR
	var en_j3 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(bien_j3 and fin_j3 and portada_j3 and en_j3 > 0 and inst._persona == "DANIEL",
		"(21)(j3) con el fichero bien, ESC desde el cartel de fin (la portada sin error: %s) y D: se esperaba JUGANDO en 2 fotogramas como DANIEL, y salió en %d fotogramas, %s, %s" % [
		str(portada_j3), en_j3, inst._persona, _foto_cartel()])
	await _a_la_portada()

	# (k1)–(k3) LA MISMA ERRATA, OTRA VEZ, AVISA OTRA VEZ. Un error está leído mientras
	# el fichero siga mal: en cuanto el juego lo lee bien, deja de estarlo, y si vuelve,
	# aunque sea letra a letra el mismo (la coma decimal de siempre), es nuevo. (k1) La
	# portada retiene por el error y se deja pasar la espera; se arregla; la D empieza
	# con el fichero bien; durante la noche se vuelve a escribir la misma errata; ESC (la
	# pausa) y ESC: la portada lo enseña, y la D del fotograma siguiente se traga.
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	_escribir_cfg(roto1)
	await _pulsar(KEY_D)
	var ret_k1 := _portada_con(err1)
	await _pasar_la_espera()
	_escribir_cfg()
	var bien_k1 := await _pulsar_y_jugar(KEY_D, 2) > 0 and is_equal_approx(r.vela, 150.0) and inst._error_cfg == ""
	_escribir_cfg(roto1)
	var n_k1 := _csvs().size()
	await _pulsar(KEY_ESCAPE)
	var pausa_k1 := inst._estado == Prueba.Estado.PAUSA
	await _pulsar(KEY_ESCAPE)
	_ok(ret_k1 and bien_k1 and pausa_k1 and _portada_con(err1),
		"(21)(k1) la portada retiene por el error (%s), arreglado la D empieza con la vela a 150 y sin error (%s), la misma errata otra vez, ESC (la pausa: %s) y ESC: se esperaba la portada con «%s» una vez y el pie «%s», y salió %s" % [
		str(ret_k1), str(bien_k1), str(pausa_k1), err1, UnaNoche.PIE_ERROR, _foto_cartel()])
	await _pulsar(KEY_D)
	await _cuadros(2)
	_ok(_portada_con(err1) and _csvs().size() == n_k1,
		"(21)(k1) la misma errata otra vez tras una noche empezada con el fichero bien, y la D en el fotograma siguiente: se esperaba que se tragara (la portada igual, con el error una vez y su pie, y %d .csv), y salió %s, %d .csv" % [
		n_k1, _foto_cartel(), _csvs().size()])
	await _pasar_la_espera()
	var en_k1 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_k1 > 0 and inst._persona == "DANIEL" and is_equal_approx(r.vela, 150.0) and _csvs().size() == n_k1 + 1,
		"(21)(k1) pasada la espera sin pulsar, la D: se esperaba JUGANDO en 2 fotogramas como DANIEL, con la vela a 150 (no 120) y un .csv nuevo (%d), y salió en %d fotogramas, %s, vela %.1f, %d .csv" % [
		n_k1 + 1, en_k1, inst._persona, r.vela, _csvs().size()])
	await _a_la_portada()
	# (k2) Lo mismo por el cartel de fin: la noche empezada con el fichero bien ACABA, su
	# cartel sale sin error, y ENTER retiene por la misma errata; la ENTER del fotograma
	# siguiente se traga.
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	_escribir_cfg(roto1)
	await _pulsar(KEY_D)
	var ret_k2 := _portada_con(err1)
	await _pasar_la_espera()
	_escribir_cfg()
	var bien_k2 := await _pulsar_y_jugar(KEY_D, 2) > 0 and is_equal_approx(r.vela, 150.0) and inst._error_cfg == ""
	var ruta_k2 := inst._grab.ruta
	_escribir_cfg(roto1)
	var fin_k2 := await _fin_admitido()
	var sin_error_k2 := fin_k2 and not _hay_parrafo(SE_JUEGA_CON_BUENOS) and inst._vista._pie == ""
	var n_k2 := _csvs().size()
	await _pulsar(KEY_ENTER)
	_ok(ret_k2 and bien_k2 and sin_error_k2 and _sigue_en_el_fin() and _veces_en_cartel(err1) == 1
		and inst._vista._pie == PIE_FIN_ERROR,
		"(21)(k2) la portada retiene por el error (%s), arreglado la D empieza con la vela a 150 y sin error (%s), la misma errata otra vez, la noche acaba (el cartel de fin sin error ni pie: %s) y ENTER: se esperaba seguir en el cartel de fin con «%s» una vez y el pie «%s», y salió %s" % [
		str(ret_k2), str(bien_k2), str(sin_error_k2), err1, PIE_FIN_ERROR, _foto_cartel()])
	await _pulsar(KEY_ENTER)
	await _cuadros(2)
	_ok(_sigue_en_el_fin() and _veces_en_cartel(err1) == 1 and inst._vista._pie == PIE_FIN_ERROR
		and _csvs().size() == n_k2 and inst._grab.ruta == ruta_k2,
		"(21)(k2) y la ENTER del fotograma siguiente: se esperaba que se tragara (el cartel de fin con «%s» una vez y su pie, %d .csv, en %s), y salió %s, %d .csv, en %s" % [
		err1, n_k2, ruta_k2, _foto_cartel(), _csvs().size(), inst._grab.ruta])
	await _a_la_portada()

	# (zo) OTRO ERROR ANTES DE ESC. Cartel de fin retenido por un error; a los 4
	# fotogramas el fichero pasa a tener otro; ESC a 10 de la retención: la portada
	# enseña el nuevo, que nadie ha leído, y abre la espera ENTERA (no se lleva la del
	# cartel de fin, que era de otro error). La D a `esp - 1` de ESC (con la espera
	# llevada ya habría empezado) se traga; pasada la espera, la D empieza.
	var bien_zo := await _noche_bien()
	var fin_zo := await _fin_admitido()
	_escribir_cfg(roto1)
	await _pulsar(KEY_ENTER)
	var retiene_zo := _sigue_en_el_fin() and _veces_en_cartel(err1) == 1 and inst._vista._pie == PIE_FIN_ERROR
	await _cuadros(3)
	_escribir_cfg(roto2, "vela.baja")
	await _cuadros(6)
	var n_zo := _csvs().size()
	await _pulsar(KEY_ESCAPE)
	_ok(bien_zo and fin_zo and retiene_zo and _portada_con(err2) and _veces_en_cartel(err1) == 0,
		"(21)(zo) retenido por un error (%s), a los 4 fotogramas el fichero tiene otro y ESC a 10 de la retención: se esperaba la portada con «%s» una vez, sin el viejo, y el pie «%s», y salió %s" % [
		str(retiene_zo), err2, UnaNoche.PIE_ERROR, _foto_cartel()])
	await _cuadros(esp - 2)
	await _pulsar(KEY_D)
	await _cuadros(2)
	_ok(_portada_con(err2) and _veces_en_cartel(err1) == 0 and _csvs().size() == n_zo,
		"(21)(zo) y la D a %d fotogramas de ESC y %d de la retención (la espera es de %d): se esperaba que se tragara (la portada con «%s» una vez y su pie, %d .csv), y salió %s, %d .csv" % [
		esp - 1, esp + 9, esp, err2, n_zo, _foto_cartel(), _csvs().size()])
	await _pasar_la_espera()
	var en_zo := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en_zo > 0 and inst._persona == "DANIEL" and is_equal_approx(r.vela, 150.0),
		"(21)(zo) pasada la espera sin pulsar, la D: se esperaba JUGANDO en 2 fotogramas como DANIEL con la vela a 150 (no 120), y salió en %d fotogramas, %s, vela %.1f, %s" % [
		en_zo, inst._persona, r.vela, _foto_cartel()])
	await _a_la_portada()

	# (w) Con `[fin] espera` a 0 no hay espera: la segunda ENTER, en el fotograma
	# siguiente, empieza (con los números de antes), como antes de la espera, y nada
	# se cuelga.
	var sin_espera := {"fin.espera": "0.0"}
	var roto1_sin := roto1.duplicate()
	roto1_sin["fin.espera"] = "0.0"
	_escribir_cfg(sin_espera)
	inst._ir_a_quien()
	await _cuadros(2)
	await _pulsar_y_jugar(KEY_D, 2)
	var fin_w := await _fin_admitido()
	var espera_w := float(inst._fin_espera)
	_escribir_cfg(roto1_sin)
	await _pulsar(KEY_ENTER)
	var retiene_w := _sigue_en_el_fin() and inst._vista._pie == PIE_FIN_ERROR
	var en_w := await _pulsar_y_jugar(KEY_ENTER, 6)
	_ok(fin_w and is_zero_approx(espera_w) and retiene_w and en_w > 0 and is_equal_approx(r.vela, 150.0),
		"(21)(w) con [fin] espera a 0: se esperaba que la primera ENTER retuviera y la segunda, en el fotograma siguiente, empezara con la vela a 150, y salió espera %.2f, retenido %s, en %d fotogramas, vela %.1f, %s" % [
		espera_w, str(retiene_w), en_w, r.vela, _foto_cartel()])
	await _a_la_portada()
	# (w2) Y con `[fin] espera` a 0, la portada que avisa al llegar tampoco espera: fin
	# sin error, se estropea, ESC y la D del fotograma siguiente empieza.
	var bien_w2 := await _noche_bien(sin_espera)
	var fin_w2 := await _fin_admitido()
	var espera_w2 := float(inst._fin_espera)
	_escribir_cfg(roto1_sin)
	await _pulsar(KEY_ESCAPE)
	var portada_w2 := _portada_con(inst._error_cfg)
	var en_w2 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(bien_w2 and fin_w2 and is_zero_approx(espera_w2) and portada_w2 and en_w2 > 0 and is_equal_approx(r.vela, 150.0),
		"(21)(w2) con [fin] espera a 0: fin sin error, se estropea, ESC (la portada con el error: %s) y la D en el fotograma siguiente: se esperaba JUGANDO en 2 fotogramas con la vela a 150, y salió espera %.2f, en %d fotogramas, vela %.1f, %s" % [
		str(portada_w2), espera_w2, en_w2, r.vela, _foto_cartel()])
	await _a_la_portada()

	# (m) Sin manos nada retiene: una noche automática no puede quedarse esperando una
	# tecla. Dos noches de 2 s con el cartel 3 s en pantalla; el fichero se estropea
	# con el cartel de la primera delante, y la segunda empieza a la primera.
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	inst._tope_noche = 2.0
	inst._auto_cartel = 3.0
	inst._auto.append({"modo": "noche", "valor": 2.0})
	inst._automatico = true
	inst._persona = "AUTOMATICO"
	inst._siguiente_auto()
	var roto_auto := false
	var f_apagada := -1
	var s_segunda := -1.0
	var pie_auto := 0
	var noches_m := 0
	var jugaba := false
	for _i in int(30.0 * FPS):
		await _cuadro()
		var juega := _jugando()
		if juega and not jugaba:
			noches_m += 1
			if noches_m == 2 and f_apagada >= 0:
				s_segunda = float(_cuadro_n - f_apagada) / FPS
		jugaba = juega
		if f_apagada < 0 and noches_m == 1 and inst._reglas.terminada:
			f_apagada = _cuadro_n
		if not roto_auto and noches_m == 1 and _sigue_en_el_fin():
			_escribir_cfg(roto1)
			roto_auto = true
		if inst._vista._pie == PIE_FIN_ERROR:
			pie_auto += 1
		if not inst._automatico:
			break
	_dato("(21)(m) sin manos: %d noches, fichero estropeado %s, de la vela apagada a la segunda noche %.2f s, %d fotogramas con el pie de retener" % [
		noches_m, str(roto_auto), s_segunda, pie_auto])
	_ok(roto_auto and noches_m == 2 and pie_auto == 0 and s_segunda > 0.0 and s_segunda <= 3.5 and not inst._automatico,
		"(21)(m) sin manos, con el fichero estropeado delante del cartel de fin, la noche siguiente empieza a la primera y nunca sale el pie de retener: se esperaban 2 noches, 0 fotogramas con el pie y la segunda a los 3 s como mucho, y salieron %d, %d y %.2f s (estropeado %s)" % [
		noches_m, pie_auto, s_segunda, str(roto_auto)])
	inst._tope_noche = 0.0
	inst._auto_cartel = 0.4
	inst._persona = ""
	await _a_la_portada()
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	# Las grabaciones de este bloque, fuera (ya están cerradas: se ha vuelto a la
	# portada con teclas).
	for f in _csvs():
		if not (f in csv_antes_21):
			DirAccess.remove_absolute(f)
	_ok(_csvs() == csv_antes_21, "(21) las grabaciones del bloque se han borrado: quedan %s" % str(_csvs()))

	# --- (26) LA ESPERA AL LLEGAR A LA PORTADA (`[ayuda] espera_portada`, 17-dic). La D es
	# también la pala derecha: quien la prueba en la portada empezaba una noche como
	# DANIEL. Con la espera, la portada no hace caso a D, F, O ni ENTER hasta que lleva esos
	# segundos a la vista desde que se llegó, sin reabrirse con cada pulsación. De serie
	# (0, la de BASE) no espera: lo mira todo lo de arriba, que empieza con la D en el
	# fotograma siguiente a `_ir_a_quien`. Sus grabaciones se borran al acabar.
	var csv_antes_26 := _csvs()
	var ep1 := {"ayuda.espera_portada": "1.0"}
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	_ok(inst.get("_espera_portada") == 0.0 and inst.call("_portada_recien_llegada") == false,
		"(26) de serie (espera_portada = 0) la portada no espera al llegar: se esperaba 0 y sin espera, y salió %s, %s" % [
		str(inst.get("_espera_portada")), str(inst.call("_portada_recien_llegada"))])
	# (a) Con 1 s, llegando con `_ir_a_quien` (el mismo camino que al abrir el juego): D, F,
	# O, ENTER, ESC, la P y la C, una cada 6 fotogramas; ninguna empieza, ESC y la P no
	# hacen nada y la C cambia de vista. Una D más a 3/4 de la espera, tragada.
	_escribir_cfg(ep1)
	inst._ir_a_quien()
	var f26 := _cuadro_n
	var n26 := _csvs().size()
	var vista26 := _nombre_vista()
	var fuera26 := 0
	var foto26 := ""
	for k: Key in [KEY_D, KEY_F, KEY_O, KEY_ENTER, KEY_ESCAPE, KEY_P, KEY_C]:
		await _pulsar(k)
		for j in 5:
			await _cuadro()
			if not _sigue_en_portada(n26):
				fuera26 += 1
				if foto26 == "":
					foto26 = _foto_cartel()
	var vista26b := _nombre_vista()
	await _cuadros(maxi(int(0.75 * FPS) - (_cuadro_n - f26), 0))
	var en26_tarde := await _pulsar_y_jugar(KEY_D, 2)
	var f_tarde := _cuadro_n - f26
	_ok(fuera26 == 0 and vista26b != vista26 and en26_tarde < 0 and _sigue_en_portada(n26),
		"(26)(a) con espera_portada = 1, D, F, O, ENTER, ESC, P y C dentro del primer segundo, y otra D a %d fotogramas: se esperaba seguir en la portada todo el rato, sin .csv nuevo, y la C cambiando de vista; salieron %d fotogramas fuera (el primero: %s), vista %s → %s, la D tardía empezó en %d" % [
		f_tarde, fuera26, foto26, vista26, vista26b, en26_tarde])
	# (b) NO SE REABRE CON CADA PULSACIÓN: pasado el segundo desde que se llegó (y a menos
	# de medio de la última D), la D empieza.
	await _cuadros(maxi(int(FPS) + 3 - (_cuadro_n - f26), 0))
	var f_bien := _cuadro_n - f26
	var en26 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(en26 > 0 and inst._persona == "DANIEL" and _csvs().size() == n26 + 1,
		"(26)(b) a %d fotogramas de llegar (la espera es de %d) y a %d de la última D tragada, la D: se esperaba JUGANDO en 2 fotogramas como DANIEL, y salió en %d, %s, %s" % [
		f_bien, int(FPS), f_bien - f_tarde, en26, inst._persona, _foto_cartel()])
	# (c) AL ACABAR UNA NOCHE: el fichero (bien) pasa a tener espera 1 durante la noche;
	# la vela se apaga y ESC: la portada, que relee, espera. D enseguida, tragada; pasado
	# el segundo, empieza.
	await _a_la_portada()
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	var juega26c := await _pulsar_y_jugar(KEY_D, 2) > 0
	_escribir_cfg(ep1)
	var fin26c := await _fin_admitido()
	await _pulsar(KEY_ESCAPE)
	var n26c := _csvs().size()
	await _pulsar(KEY_D)
	await _cuadros(2)
	var trag26c := _sigue_en_portada(n26c)
	await _cuadros(int(FPS))
	var en26c := await _pulsar_y_jugar(KEY_D, 2)
	_ok(juega26c and fin26c and trag26c and en26c > 0,
		"(26)(c) al acabar una noche y ESC (el fichero con espera 1): se esperaba que la D enseguida se tragara (%s) y la de pasado el segundo empezara, y salió en %d fotogramas, %s (jugó %s, fin %s)" % [
		str(trag26c), en26c, _foto_cartel(), str(juega26c), str(fin26c)])
	# (d) AL DEJAR UNA NOCHE desde la pausa (ESC y ESC): lo mismo.
	await _pulsar(KEY_ESCAPE)
	var pausa26d := inst._estado == Prueba.Estado.PAUSA
	await _pulsar(KEY_ESCAPE)
	var n26d := _csvs().size()
	await _pulsar(KEY_D)
	await _cuadros(2)
	var trag26d := _sigue_en_portada(n26d)
	await _cuadros(int(FPS))
	var en26d := await _pulsar_y_jugar(KEY_D, 2)
	_ok(pausa26d and trag26d and en26d > 0,
		"(26)(d) al dejar la noche desde la pausa (%s): se esperaba que la D enseguida se tragara (%s) y la de pasado el segundo empezara, y salió en %d fotogramas, %s" % [
		str(pausa26d), str(trag26d), en26d, _foto_cartel()])
	await _a_la_portada()
	# (e) CON EL AVISO DE UN ERROR SIN LEER, MANDA LA ESPERA MÁS LARGA. [fin] espera es 0,5 s.
	# (e1) La de llegar, 1 s, es la larga: sin pulsar, una D a 0,75 s (ya pasada la del
	# aviso) se traga; a 1 s y pico, empieza, con los números de ANTES (vela 150).
	var llega_e1 := await _llegar_con_error("1.0", roto1)
	var f_e1 := _cuadro_n
	var n_e1 := _csvs().size()
	await _cuadros(int(0.75 * FPS) - 1)
	await _pulsar(KEY_D)
	await _cuadros(2)
	var trag_e1 := _portada_con(err1) and _csvs().size() == n_e1
	await _cuadros(maxi(int(FPS) + 3 - (_cuadro_n - f_e1), 0))
	var en_e1 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(llega_e1 and trag_e1 and en_e1 > 0 and is_equal_approx(r.vela, 150.0),
		"(26)(e1) espera_portada 1 s y el aviso sin leer (0,5 s), sin pulsar: se esperaba que la D a 0,75 s se tragara (%s) y la de pasado 1 s empezara con la vela a 150, y salió en %d fotogramas, vela %.1f, %s (llegó con el error: %s)" % [
		str(trag_e1), en_e1, r.vela, _foto_cartel(), str(llega_e1)])
	await _a_la_portada()
	# (e2) NO SE PISAN: una D tragada por la espera de llegar también reabre la del aviso.
	# D cada 18 fotogramas (0,3 s) hasta pasado el segundo: la última, a más de 1 s de
	# llegar pero a 18 fotogramas de la anterior (menos de los 30 del aviso), se traga.
	# Pasada la espera del aviso sin pulsar, empieza.
	var llega_e2 := await _llegar_con_error("1.0", roto1)
	var f_e2 := _cuadro_n
	var n_e2 := _csvs().size()
	var fuera_e2 := 0
	while _cuadro_n - f_e2 < int(FPS) + 4:
		await _cuadros(17)
		await _pulsar(KEY_D)
		if not (_portada_con(err1) and _csvs().size() == n_e2):
			fuera_e2 += 1
	await _cuadros(2)
	var f_ult_e2 := _cuadro_n - f_e2
	var trag_e2 := _portada_con(err1) and _csvs().size() == n_e2
	await _pasar_la_espera()
	var en_e2 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(llega_e2 and fuera_e2 == 0 and trag_e2 and en_e2 > 0 and is_equal_approx(r.vela, 150.0),
		"(26)(e2) espera_portada 1 s y el aviso sin leer, D cada 18 fotogramas hasta %d de llegar: se esperaba que todas se tragaran (%d fuera; la última, %s) y que pasada la espera del aviso la D empezara con la vela a 150, y salió en %d fotogramas, vela %.1f, %s" % [
		f_ult_e2, fuera_e2, str(trag_e2), en_e2, r.vela, _foto_cartel()])
	await _a_la_portada()
	# (e3) La del aviso es la larga (la de llegar, 0,2 s): sin pulsar, a 0,4 s la de llegar
	# ya pasó pero la del aviso no, y la D se traga; pasada la del aviso, empieza.
	var llega_e3 := await _llegar_con_error("0.2", roto1)
	await _cuadros(int(0.4 * FPS) - 1)
	var ya_e3: bool = inst.call("_portada_recien_llegada") == false
	var n_e3 := _csvs().size()
	await _pulsar(KEY_D)
	await _cuadros(2)
	var trag_e3 := _portada_con(err1) and _csvs().size() == n_e3
	await _pasar_la_espera()
	var en_e3 := await _pulsar_y_jugar(KEY_D, 2)
	_ok(llega_e3 and ya_e3 and trag_e3 and en_e3 > 0 and is_equal_approx(r.vela, 150.0),
		"(26)(e3) espera_portada 0,2 s y el aviso sin leer (0,5 s): a 0,4 s la de llegar ya pasó (%s) y la D se traga por el aviso (%s); pasada su espera, se esperaba JUGANDO con la vela a 150, y salió en %d fotogramas, vela %.1f, %s" % [
		str(ya_e3), str(trag_e3), en_e3, r.vela, _foto_cartel()])
	await _a_la_portada()
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	for f in _csvs():
		if not (f in csv_antes_26):
			DirAccess.remove_absolute(f)
	_ok(_csvs() == csv_antes_26, "(26) las grabaciones del bloque se han borrado: quedan %s" % str(_csvs()))

	# --- (27) LAS MEJORES NOCHES CON LOS NÚMEROS DE AHORA (`[ayuda] mejores_de_ahora`,
	# 17-dic). Grabaciones fabricadas en su propia carpeta (dentro de la de la sonda):
	# DANIEL con la huella de ahora (con la opción apagada) y con otra, mejor; FÁTIMA con
	# la de ahora (con la opción encendida) y sin huella, mejor; LUCÍA sin huella, la más
	# nueva. Encendida, la portada solo enseña las dos de ahora; la ENTER sigue siendo
	# «JUGAR COMO LUCÍA» y las noches que cuentan para las pistas, todas. Apagada, como
	# siempre. Y encendida con un número cambiado, ninguna.
	var dir27 := SOLO_AQUI.path_join("mejores27")
	DirAccess.make_dir_recursive_absolute(dir27)
	for f in DirAccess.get_files_at(dir27):
		DirAccess.remove_absolute(dir27.path_join(f))
	var mda := {"ayuda.mejores_de_ahora": "true"}
	_escribir_cfg(mda)
	var n27 := Numeros.new()
	n27.leer(_ruta_cfg)
	var h27_off: String = n27.call("huella_con", {"ayuda.mejores_de_ahora": false}) if n27.has_method("huella_con") else ""
	var h27_on: String = n27.huella()
	_grabacion_huella(dir27.path_join("20991201-100000_DANIEL_noche.csv"), "DANIEL", h27_off, 300.0, 2)
	_grabacion_huella(dir27.path_join("20991202-100000_DANIEL_noche.csv"), "DANIEL", "deadbeef", 900.0, 4)
	_grabacion_huella(dir27.path_join("20991203-100000_FATIMA_noche.csv"), "FÁTIMA", h27_on, 100.0, 1)
	_grabacion_huella(dir27.path_join("20991204-100000_FATIMA_noche.csv"), "FÁTIMA", "", 1200.0, 3)
	_grabacion_huella(dir27.path_join("20991205-100000_LUCIA_noche.csv"), "LUCÍA", "", 50.0, 0)
	inst._dir_registro = dir27
	inst._ir_a_quien()
	await _cuadros(2)
	await _capturar("portada_mejores_de_ahora")
	var par27 := _parrafos().duplicate()
	_ok(h27_off != "" and h27_off != h27_on and _hay_parrafo("DANIEL · 2 HORAS · 5:00") and not _hay_parrafo("DANIEL · 4 HORAS")
		and _hay_parrafo("FÁTIMA · 1 HORA · 1:40") and not _hay_parrafo("FÁTIMA · 3 HORAS") and not _hay_parrafo("LUCÍA ·"),
		"(27) con mejores_de_ahora = true, la portada solo cuenta las noches con la huella de ahora (con la opción apagada o encendida: %s / %s): se esperaban «DANIEL · 2 HORAS · 5:00» y «FÁTIMA · 1 HORA · 1:40», sin la de otra huella ni las de sin huella, y salió %s" % [
		h27_off, h27_on, str(par27)])
	_ok(_opcion("ENTER") == "JUGAR COMO LUCÍA" and inst._noches_de("DANIEL") == 2 and inst._noches_de("FÁTIMA") == 2,
		"(27) encendida, la ENTER y las pistas salen de todas las noches: se esperaba «JUGAR COMO LUCÍA» y 2 noches de DANIEL y de FÁTIMA, y salió «%s», %d y %d" % [
		_opcion("ENTER"), inst._noches_de("DANIEL"), inst._noches_de("FÁTIMA")])
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	_ok(_hay_parrafo("DANIEL · 4 HORAS · 15:00") and _hay_parrafo("FÁTIMA · 3 HORAS · 20:00") and _hay_parrafo("LUCÍA · NINGUNA HORA · 0:50")
		and not _hay_parrafo("DANIEL · 2 HORAS") and _opcion("ENTER") == "JUGAR COMO LUCÍA",
		"(27) de serie (mejores_de_ahora = false), como siempre: todas las noches mezcladas, y la ENTER «JUGAR COMO LUCÍA»; salió %s, «%s»" % [
		str(_parrafos()), _opcion("ENTER")])
	_escribir_cfg({"ayuda.mejores_de_ahora": "true", "vela.inicial": "151.0"})
	inst._ir_a_quien()
	await _cuadros(2)
	_ok(not _hay_parrafo("DANIEL ·") and not _hay_parrafo("FÁTIMA ·") and not _hay_parrafo("LUCÍA ·")
		and _opcion("ENTER") == "JUGAR COMO LUCÍA",
		"(27) encendida y con un número cambiado (vela.inicial 151), ninguna noche cuenta para la portada, y la ENTER sigue «JUGAR COMO LUCÍA»: salió %s, «%s»" % [
		str(_parrafos()), _opcion("ENTER")])
	inst._dir_registro = _registro
	for f in DirAccess.get_files_at(dir27):
		DirAccess.remove_absolute(dir27.path_join(f))
	DirAccess.remove_absolute(dir27)
	_escribir_cfg()
	inst._ir_a_quien()
	await _cuadros(2)
	_ok(not DirAccess.dir_exists_absolute(dir27) and _csvs() == csv_antes_26,
		"(27) la carpeta de las grabaciones fabricadas se ha borrado y la sonda vuelve a la suya: %s" % str(_csvs()))

	# --- (k) una noche que se cierra con la ventana, y la juega otra persona: la
	# vista de la C de la noche dejada no pasa a ella (17).
	await _pulsar(KEY_F)
	await _cuadros(2)
	_ok(_jugando(), "(k) F empieza la noche 4")
	_ok(inst._persona == "FÁTIMA" and _nombre_vista() == "SEGUIMIENTO" and inst._camara_grande.alta < 0.05,
		"(17) FÁTIMA empieza en SEGUIMIENTO mirando a la nave (%s, %s, alta %.3f)" % [
		inst._persona, _nombre_vista(), inst._camara_grande.alta])
	var ruta4 := inst._grab.ruta
	await _segundos(1.0)
	inst.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	await _cuadros(2)
	_ok(not inst._grab.abierta(), "(k) al cerrar la ventana se cierra la grabación")
	var vieja := inst
	inst = null
	vieja.queue_free()
	await _cuadros(3)

	# --- (k) las grabaciones
	var lista := _csvs()
	_ok(lista.size() == 6, "(k) seis grabaciones (una por sesión, con la de INVITADO y la de sin manos): %s" % str(lista))
	var huellas: Dictionary = {}
	for ruta in lista:
		var g := _leer_csv(ruta)
		var cab: Dictionary = g["cab"]
		var filas: Array[PackedStringArray] = g["filas"]
		var nombre := ruta.get_file()
		_ok(str(cab.get("juego", "")) == "una_noche", "(k) %s: juego=una_noche" % nombre)
		var h := str(cab.get("huella", ""))
		_ok(h.length() == 8 and h.is_valid_hex_number(), "(k) %s: huella de 8 hex («%s»)" % [nombre, h])
		huellas[ruta] = h
		_ok(str(cab.get("numeros", "")) == _ruta_cfg, "(k) %s: numeros=%s" % [nombre, str(cab.get("numeros", ""))])
		_ok(int(g["n_claves"]) >= 40, "(k) %s: líneas n.* (%d)" % [nombre, int(g["n_claves"])])
		var quien := "INVITADO" if ruta == ruta_inv else ("FÁTIMA" if ruta == ruta4 else "DANIEL")
		if ruta == ruta_auto:
			_ok(str(cab.get("automatico", "")) == "1" and str(cab.get("persona", "")) == "AUTOMATICO",
				"(20) %s: persona AUTOMATICO y automatico=1" % nombre)
			_ok(cab.has("tope_noche") and is_equal_approx(float(cab.get("tope_noche", 0)), 15.0),
				"(20) %s: tope_noche=15 en la cabecera («%s»)" % [nombre, str(cab.get("tope_noche", ""))])
		else:
			_ok(str(cab.get("automatico", "")) == "0" and str(cab.get("persona", "")) == quien, "(k) %s: persona y automatico" % nombre)
			_ok(not cab.has("tope_noche"), "(k) %s: sin tope_noche (no es automática)" % nombre)
		var ini := _cuenta(filas, "tramo_ini")
		var fin := _cuenta(filas, "tramo_fin")
		_ok(ini == fin and fin >= 1, "(k) %s: un tramo_fin por noche (%d inicios, %d finales)" % [nombre, ini, fin])
		_ok(_cuenta(filas, "n_fin") == _cuenta(filas, "tramo_fin", "vela"), "(k) %s: un n_fin por noche acabada" % nombre)
		_ok(_cuenta(filas, "tramo_fin", "cierre") <= 1, "(k) %s: ningún cierre repetido" % nombre)
		_ok(bool(g["cerrada"]), "(k) %s: el fichero quedó cerrado" % nombre)
		if ruta == ruta1:
			_ok(_cuenta(filas, "n_toca") == toques1, "(k) noche 1: los n_toca apuntados (%d) son los toques del cartel (%d)" % [_cuenta(filas, "n_toca"), toques1])
			_ok(_cuenta(filas, "n_hora") == horas1 and _cuenta(filas, "n_alba") == 1, "(k) noche 1: n_hora y n_alba")
			var nf := _fila(filas, "n_fin")
			_ok(nf.size() > 5 and int(nf[4]) == horas1 and nf[5] == "1" and absf(float(nf[3]) - reloj1) < 0.02,
				"(k) noche 1: n_fin dice lo mismo que el cartel: %s" % str(nf))
			_ok(_cuenta(filas, "tramo_fin", "vela") == 1, "(k) noche 1 acabada por la vela")
		elif ruta == ruta2:
			_ok(_cuenta(filas, "n_alba") == 1 and _cuenta(filas, "tramo_fin", "vela") == 1, "(e) noche 2: alba y fin por la vela en la grabación")
		elif ruta == ruta3:
			_ok(_cuenta(filas, "tramo_fin", "abandono") == 1 and _cuenta(filas, "n_fin") == 0, "(h) noche 3: tramo_fin abandono y sin n_fin")
		elif ruta == ruta4:
			_ok(_cuenta(filas, "tramo_fin", "cierre") == 1, "(k) noche 4: un «cierre» al cerrar la ventana")
		elif ruta == ruta_inv:
			_ok(_cuenta(filas, "tramo_fin", "abandono") == 1 and _cuenta(filas, "n_fin") == 0, "(4) la noche de INVITADO: abandono y sin n_fin")
		elif ruta == ruta_auto:
			_ok(_cuenta(filas, "tramo_fin", "vela") == 1 and _cuenta(filas, "n_fin") == 1,
				"(20) la noche sin manos: acabada por la vela, con su n_fin")
	_ok(str(huellas.get(ruta1, "")) != str(huellas.get(ruta2, "")), "(i) la noche 2 tiene otra huella (%s / %s)" % [str(huellas.get(ruta1, "")), str(huellas.get(ruta2, ""))])

	# --- (l) lo que nunca sale
	_dato("(l) oídos en toda la sonda: %s" % str(_oidos_todos.keys()))
	_dato("(l) sonados de verdad en toda la sonda: %s" % str(_sonados_todos.keys()))
	for p in PROHIBIDOS_OIDO:
		_ok(not _oidos_todos.has(p) and not _sonados_todos.has(p), "(l) nunca suena «%s»" % p)
	_ok(_mesa_sin_mesa.is_empty(),
		"(24) sin [sonido] cripta y mesa_cripta (toda la sonda menos su bloque) no suena nada de la mesa nueva: %s" % str(_mesa_sin_mesa.keys()))
	_ok(_mesa_2d_con_mesa.is_empty(),
		"(24) con la mesa de cripta no suena ningún golpe del 2D: %s" % str(_mesa_2d_con_mesa.keys()))
	_ok(_bucle_fuera == 0,
		"(24) el aire y la llama no suenan nunca en la portada ni sin la mesa de cripta: %d fotogramas (%s)" % [_bucle_fuera, _bucle_fuera_ej])
	_ok(_cripta_sin_cripta.is_empty(),
		"(23) con [sonido] cripta = false (toda la sonda menos su bloque) no suena nada de cripta: %s" % str(_cripta_sin_cripta.keys()))
	_ok(_sonados_todos.has("campanada_mediana") and _sonados_todos.has("alba"),
		"(l) los reproductores se ven sonar (campanada_mediana y alba): %s" % str(_sonados_todos.keys()))
	# (20) Lo de abajo es «nunca pasa»: antes, que se ha llegado a mirar.
	_ok(not _avisos.is_empty() and not _pies_vistos.is_empty(),
		"(20) se han visto avisos (%d) y pies de la campana (%d) que revisar" % [_avisos.size(), _pies_vistos.size()])
	_ok(_marcador_mirado > 0, "(20) se ha mirado el marcador (%d fotogramas)" % _marcador_mirado)
	_ok(_pies_medidos > 0, "(20) se han medido pies de la campana contra su bloque (%d)" % _pies_medidos)
	_ok(_armadas_vistas > 0 and _avisos.has(P_ALBA),
		"(20) se han visto la pista de ARMADA (%d veces) y el aviso del alba (%s)" % [_armadas_vistas, str(_avisos.has(P_ALBA))])
	_ok(_fin_mirado > 0, "(20) se ha visto el cartel de fin en el fin (%d fotogramas)" % _fin_mirado)
	_ok(_armada_otra == "", "(14) cada pista de ARMADA vista decía lo que tocaba: %s" % _armada_otra)
	var malos := PackedStringArray()
	var cifra := RegEx.create_from_string("BOLA [0-9]")
	var textos: Array[String] = []
	textos.assign(_avisos)
	for k: String in _pies_vistos:
		textos.append(k)
	for t in textos:
		if t.find("CAZA") >= 0 or cifra.search(t) != null or t.find("PILOTO") >= 0 \
				or t.find("NO LLEGA") >= 0 or t.find("COMPLETA UN RECORRIDO") >= 0 \
				or t.find("BOLA PERDIDA ·") >= 0 or t.find("TÚ JUEGAS") >= 0:
			malos.append(t)
	_ok(malos.is_empty(), "(l) textos del marcador que no deberían salir: %s" % str(malos))
	_ok(not _caza_vista, "(l) el marcador nunca pinta la caza")
	_ok(_pie_mal == "", "(l) bajo la cifra grande pone siempre REPIQUE («%s»)" % _pie_mal)
	_ok(_armada_mentira == 0, "(l) la pista de ARMADA nunca sale con la campana sin armar (%d)" % _armada_mentira)
	_ok(_alba_mentira == 0, "(4) el aviso del alba nunca sale con el alba ya hecho (%d)" % _alba_mentira)
	_ok(_fin_fuera_de_fin == 0, "(l) ningún cartel de fin fuera del fin (%d fotogramas)" % _fin_fuera_de_fin)
	_dato("(l) avisos del marcador en toda la sonda: %s" % str(_avisos))
	_dato("(5) pies de la campana vistos: %s" % str(_pies_vistos.keys()))
	_ok(_pies_anchos.is_empty(), "(5) ningún pie de la campana más ancho que su bloque: %s" % str(_pies_anchos))
	_ok(_caja_vista, "(1) se ha visto la caja del candelero")
	_ok(_tapan == 0, "(1) nada del marcador encima del candelero: %d fotogramas (%d jugando), el primero %s" % [_tapan, _tapan_jugando, _tapa_ej])
	_ok(_tapan_vista == 0, "(1) nada de la pantalla de la prueba (panel plano, cinta, destellos) encima del candelero, con vela_2d o sin él: %d fotogramas, el primero %s" % [_tapan_vista, _tapa_vista_ej])
	# (15) La vela en todos los fotogramas dibujados de la sonda. Antes, que se ha
	# llegado a mirar en una vista sin sitio jugando, en la pausa, en el fin y en la
	# portada.
	var casos_faltan := PackedStringArray()
	for v: String in VISTAS_PLANAS:
		for e: String in ["JUGANDO", "FIN"]:
			if int(_vela_casos.get("%s/%s" % [v, e], 0)) == 0:
				casos_faltan.append("%s/%s" % [v, e])
	for c: String in ["RASANTE/PAUSA", "RASANTE/QUIEN"]:
		if int(_vela_casos.get(c, 0)) == 0:
			casos_faltan.append(c)
	_dato("(15) la vela, fotogramas dibujados en las vistas sin sitio: %s" % str(_vela_casos))
	_ok(_vela_mirados > 0 and casos_faltan.is_empty(),
		"(15) se ha mirado la vela en %d fotogramas dibujados, también jugando, en la pausa, en el fin y en la portada en las vistas sin sitio (faltan %s)" % [
		_vela_mirados, ", ".join(casos_faltan)])
	_ok(_vela_mal == 0,
		"(15) en ningún fotograma dibujado salen los dos, ni ninguno, ni el que no toca: %d (%s), el primero %s" % [
		_vela_mal, str(_vela_mal_por), _vela_mal_ej])

	print("sonda_una_noche: %d comprobaciones, %d fallos" % [_n, _fallos])
	quit(0 if _fallos == 0 else 1)
