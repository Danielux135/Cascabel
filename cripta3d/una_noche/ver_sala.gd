extends "res://cripta3d/grande/cripta_grande.gd"

## UNA NOCHE · VER LA SALA. Una escena para MIRAR el candelero y la luz de la
## sala en cada estado de la noche, sin jugar: la mesa grande con un `MundoNoche`
## y una noche QUIETA (`prueba/noche.gd`, que nadie avanza) puesta a mano.
##
## El candelero es UNO y va colgado de la cámara de juego, abajo a la izquierda:
## sale igual en la nave y en el ábside, y lo que cambia de una planta a otra es
## la sala de detrás (y de dónde sale el jirón del toque).
##
##     python cripta3d/herramientas/godot3d.py escena res://cripta3d/una_noche/ver_sala.tscn --fotogramas 200 -- --sala-capturas=C:/ruta --estado=armada --planta=abside
##
## OPCIONES (detrás de `--`; además de las de siempre: --cada, --toma,
## --sin-marcador, --calidad…)
##   --estado=   (por defecto, encendida)
##       penumbra     la vela sin encender, la sala en penumbra
##       encendida    la vela ardiendo, la esquila en reposo
##       reposo       igual, dicho con su nombre (carga 0)
##       cargando     la esquila a media carga: se inclina y empieza a brillar
##       llena        la carga entera sin armar: inclinada del todo y encendida
##       armada       la campana armada: brilla fuerte y tiembla
##       toque        se toca: la esquila voltea, el jirón baja a la llama y el
##                    cirio crece (y prende con fogonazo)
##       gota         cae una gota de cera del cirio
##       derrame      se derrama repique: chispas de la esquila
##       baja         la vela por debajo del umbral: la llama tiembla
##       hora         se cumple una hora: su velita prende con fogonazo
##       hora2 hora3  dos o tres velitas encendidas
##       alba         el alba ya llegada: la velita alba encendida, la sala cálida
##       amanece      llega el alba: la velita alba prende y la sala se calienta
##       apagandose   la vela se acaba: la llama se va y sale el humo
##       apagada      la noche ya terminada: sala a oscuras, las velitas siguen
##   --vela=0..1      el alto del cirio (vela/tope); cada estado trae el suyo.
##                    1 / 0,5 / 0,15 son las tres vistas de «cuánta vela queda»
##   --animas=0..6    cuántas ánimas encendidas
##   --horas=0..3     cuántas horas cumplidas (velitas encendidas)
##   --carga=0..1     la carga de la campana (la esquila se inclina)
##   --planta=nave|abside   dónde se CLAVA la bola, y con ella la cámara de juego
##   --bola=baja|alta       a la altura de las palas de esa planta, o arriba
##   --adelanto=S     cuánto antes de cada captura se dispara el suceso (toque,
##                    gota, derrame, hora, amanece, apagandose). La primera
##                    captura es a los 2,0 s y las demás cada `--cada`: el suceso
##                    se repite antes de cada una (amanece y apagandose, una vez)
##   --sala-capturas=<carpeta>   guarda ahí una captura a los 2,0 s y luego cada
##                    `--cada` (sala_<estado>_<planta>_NN.png). NO enciende el
##                    jugador automático (el `--capturas=` de siempre sí, y por
##                    eso aquí no se usa)
##   --sala-cuantas=N cuántas capturas (3 por defecto)
##   --cera=N         cuánta cera se ha ganado en toda la vida: las velas que se
##                    quedan encendidas en la sala (por defecto 0, ninguna)
##   --contar         imprime las cuentas del candelero cada segundo
##   --sin-noche      el mundo sin noche (`noche == null`): la sala de siempre y
##                    el candelero quieto, sin llama
##
## La bola se queda CLAVADA donde se pide (se la vuelve a poner en cada paso de
## física, sin velocidad) y no hay jugador automático ni criaturas: así dos
## capturas del mismo sitio solo cambian en lo que cambia la noche.

const MundoNoche := preload("res://cripta3d/una_noche/mundo_noche.gd")
const Noche := preload("res://cripta3d/prueba/noche.gd")

const ESTADOS_SALA: Array[String] = ["penumbra", "encendida", "reposo", "cargando", "llena",
	"armada", "toque", "gota", "derrame", "baja", "hora", "hora2", "hora3", "alba", "amanece",
	"apagandose", "apagada"]
## Dónde se clava la bola (px de mesa).
const BOLA_NAVE_BAJA := Vector2(200.0, 1130.0)
const BOLA_NAVE_ALTA := Vector2(285.0, 800.0)
const BOLA_ABSIDE_BAJA := Vector2(200.0, 468.0)
const BOLA_ABSIDE_ALTA := Vector2(140.0, 205.0)
## Cuánto antes de la captura cae cada suceso: el jirón a medio camino, la gota
## cayendo, las chispas en el aire, la velita en pleno fogonazo, el alba a medio
## calentar y el humo ya subiendo.
const ADELANTO := {"toque": 0.30, "gota": 0.30, "derrame": 0.12, "hora": 0.15,
	"amanece": 1.5, "apagandose": 0.7}
## Los sucesos que pasan una sola vez.
const UNA_VEZ: Array[String] = ["amanece", "apagandose"]

var _estado_sala := "encendida"
var _vela_pedida := -1.0
var _animas_pedidas := -1
var _horas_pedidas := -1
var _carga_pedida := -1.0
var _sitio_bola := BOLA_NAVE_BAJA
var _planta := "nave"
var _adelanto := -1.0
var _contar := false
var _noche_quieta: Noche = null
var _sucesos_hechos := 0
var _cuentas_hechas := 0
var _con_piloto := false
var _sin_noche := false
var _dir_sala := ""
var _sala_cuantas := 3
var _sala_hechas := 0
var _cera_pedida := 0

func _ready() -> void:
	var altura := "baja"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--estado="):
			var e := arg.trim_prefix("--estado=")
			if ESTADOS_SALA.has(e):
				_estado_sala = e
			else:
				print("VER SALA: no conozco el estado «%s»; pongo «encendida»" % e)
		elif arg.begins_with("--vela="):
			_vela_pedida = clampf(float(arg.trim_prefix("--vela=")), 0.0, 1.0)
		elif arg.begins_with("--animas="):
			_animas_pedidas = clampi(int(arg.trim_prefix("--animas=")), 0, 6)
		elif arg.begins_with("--horas="):
			_horas_pedidas = clampi(int(arg.trim_prefix("--horas=")), 0, 3)
		elif arg.begins_with("--carga="):
			_carga_pedida = clampf(float(arg.trim_prefix("--carga=")), 0.0, 1.0)
		elif arg.begins_with("--planta="):
			_planta = "abside" if arg.trim_prefix("--planta=") == "abside" else "nave"
		elif arg.begins_with("--bola="):
			altura = arg.trim_prefix("--bola=")
		elif arg.begins_with("--adelanto="):
			_adelanto = maxf(float(arg.trim_prefix("--adelanto=")), 0.0)
		elif arg.begins_with("--sala-capturas="):
			_dir_sala = arg.trim_prefix("--sala-capturas=")
		elif arg.begins_with("--sala-cuantas="):
			_sala_cuantas = maxi(int(arg.trim_prefix("--sala-cuantas=")), 1)
		elif arg.begins_with("--cera="):
			_cera_pedida = maxi(int(arg.trim_prefix("--cera=")), 0)
		elif arg == "--contar":
			_contar = true
		elif arg == "--piloto":
			_con_piloto = true
		elif arg == "--sin-noche":
			_sin_noche = true
	if _planta == "abside":
		_sitio_bola = BOLA_ABSIDE_ALTA if altura == "alta" else BOLA_ABSIDE_BAJA
	else:
		_sitio_bola = BOLA_NAVE_ALTA if altura == "alta" else BOLA_NAVE_BAJA
	if _adelanto < 0.0:
		_adelanto = float(ADELANTO.get(_estado_sala, 0.3))
	if _dir_sala != "":
		DirAccess.make_dir_recursive_absolute(_dir_sala)
	super._ready()
	get_window().title = "Cascabel 3D · UNA NOCHE · la sala"
	piloto = _con_piloto
	(mundo as MundoNoche).poner_cera(_cera_pedida)
	for c: Criatura in caza.principales():
		if c.activa:
			caza.activar(c.especie, false)
	_clavar_bola()
	print("VER SALA: estado %s, bola en %s, vela %.2f, ánimas %.0f de 6, horas %d%s%s" % [
		_estado_sala, str(_sitio_bola), _noche_quieta.vela / _noche_quieta.vela_tope,
		floorf(6.0 * _noche_quieta.animas / _noche_quieta.animas_por_hora + 1e-6),
		_noche_quieta.horas_cumplidas, " · ALBA" if _noche_quieta.alba else "",
		" · TERMINADA" if _noche_quieta.terminada else ""])

func _nuevo_mundo() -> MundoCripta:
	var m := MundoNoche.new()
	_noche_quieta = Noche.new()
	_poner_estado(_noche_quieta)
	m.noche = null if _sin_noche else _noche_quieta
	return m

## La noche en el estado pedido. No se avanza nunca: es una foto.
func _poner_estado(n: Noche) -> void:
	n.vela_tope = 200.0
	n.horas_alba = 4
	n.animas_por_hora = 180.0
	n.reiniciar()
	n.en_saque = false
	n.encendida = _estado_sala != "penumbra"
	var vela := 0.85
	var animas := 0
	var carga := 0.0
	var horas := 0
	match _estado_sala:
		"cargando":
			carga = 0.6
		"llena":
			carga = 1.0
		"armada":
			carga = 1.0
			n.armada = true
		"derrame":
			carga = 0.5
		"baja":
			vela = 0.06
		"hora":
			horas = 0
		"hora2":
			horas = 2
			animas = 3
		"hora3":
			horas = 3
			animas = 1
		"alba":
			horas = 4
			n.alba = true
			animas = 2
		"amanece":
			horas = 3
			animas = 5
		"apagandose":
			vela = 0.04
		"apagada":
			vela = 0.0
			horas = 2
			animas = 2
			n.terminada = true
	if _vela_pedida >= 0.0:
		vela = _vela_pedida
	if _animas_pedidas >= 0:
		animas = _animas_pedidas
	if _carga_pedida >= 0.0:
		carga = _carga_pedida
	if _horas_pedidas >= 0 and _estado_sala != "alba":
		horas = _horas_pedidas
	n.horas_cumplidas = horas
	n.vela = vela * n.vela_tope
	n.animas = float(animas) / 6.0 * n.animas_por_hora
	n.carga = carga
	n.hora = n.horas_cumplidas + 1

# ------------------------------------------------------------------ cada paso

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_clavar_bola()
	_disparar_sucesos()
	if _contar and _tiempo >= 1.0 + float(_cuentas_hechas) and _cuentas_hechas < 12:
		_cuentas_hechas += 1
		var mn := mundo as MundoNoche
		print("CONTAR a los %.1f s: %s · llama en %s · caja %s" % [_tiempo, str(mn.contar()),
			str(mn.llama_en_pantalla()), str(mn.candelero_en_pantalla())])

func _process(delta: float) -> void:
	super._process(delta)
	if _dir_sala != "" and _sala_hechas < _sala_cuantas \
			and _tiempo > 2.0 + float(_sala_hechas) * _cada:
		_capturar("%s/sala_%s_%s_%02d.png" % [_dir_sala, _estado_sala, _planta, _sala_hechas])
		_sala_hechas += 1

## La bola, quieta donde se ha pedido.
func _clavar_bola() -> void:
	for b in mesa.bolas:
		if not b.viva:
			continue
		b.en_carril = false
		b.rampa = -1
		b.platillo = -1
		b.capa = Mesa.CAPA_TABLERO
		b.pos = _sitio_bola
		b.vel = Vector2.ZERO
		break

## Los sucesos, a su hora: unas décimas antes de cada captura.
func _disparar_sucesos() -> void:
	if not ADELANTO.has(_estado_sala):
		return
	if UNA_VEZ.has(_estado_sala) and _sucesos_hechos >= 1:
		return
	var cuando := 2.0 + float(_sucesos_hechos) * _cada - _adelanto
	if _tiempo < cuando:
		return
	_sucesos_hechos += 1
	var mn := mundo as MundoNoche
	match _estado_sala:
		"toque":
			mn.toque(12.0)
		"gota":
			mn.gota()
		"derrame":
			mn.derrame()
		"hora":
			# Una velita más cada vez, hasta las tres de la noche.
			if _noche_quieta.horas_cumplidas < 3:
				_noche_quieta.horas_cumplidas += 1
				_noche_quieta.hora = _noche_quieta.horas_cumplidas + 1
			mn.hora(_noche_quieta.horas_cumplidas)
		"amanece":
			_noche_quieta.horas_cumplidas = _noche_quieta.horas_alba
			_noche_quieta.alba = true
			mn.hora(_noche_quieta.horas_cumplidas)
			mn.alba()
		"apagandose":
			_noche_quieta.vela = 0.0
			_noche_quieta.terminada = true
			mn.apagar()
	print("VER SALA: %s a los %.2f s" % [_estado_sala, _tiempo])
