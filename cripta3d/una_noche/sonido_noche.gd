extends "res://render/nodo_sonido.gd"

## EL SONIDO DE «UNA NOCHE», encima del de siempre.
##
## Hereda del nodo de sonido de la mesa y le suma los once sonidos nuevos de
## `sonido/` (generados por `herramientas/sonidos_noche.py`, sin ninguna voz).
## Lo que ya sonaba sigue sonando igual, salvo:
##   * CALLADOS: lo que en la prueba decía otra cosa y aquí sobra.
##   * CAMBIOS: lo que la mesa pide con un nombre y aquí suena con otro
##     (la base pide «atrasar» al armarse la campana: aquí es la esquila).
##
## Voces: «alba» y «hora» tienen su reproductor propio (no se cortan por nada);
## campanadas y esquilas van en una rueda de ocho, y lo de la vela en una de dos.
## Una hora (golpe y hasta tres campanadas de 2,5 s cada 0,9 s) más un tintín de
## carga caben a la vez sin pisarse.
##
## NIVELES. El volumen final de cada sonido es su `db` de aquí + el interruptor
## de su grupo (`campanas_db`, `esquila_db`, `vela_db`, que salen de numeros.cfg).
## Los wav nuevos salen a pico -3 dBFS; el `db` de aquí los deja en la liga de los
## de la mesa (pico de cada uno, ya con su `db`): bumper -9,4 · banco -8,1 ·
## rampa_fuerte -5,6 · atrasar -7,3 · combo -3,2. La tabla entera está en la
## respuesta del paquete y en `AJUSTES_NOCHE`.

const RUTA_NOCHE := "res://cripta3d/una_noche/sonido/%s.wav"
const NUEVOS: Array[String] = ["campanada_chica", "campanada_mediana", "campanada_grande",
	"hora", "alba", "esquila_carga", "esquila_armada", "cera_cae", "vela_enciende",
	"vela_baja", "vela_apagada"]
const CALLADOS: Array[String] = ["rampa_fuerte", "combo", "salvaguarda", "reloj"]
const CAMBIOS := {"atrasar": "esquila_armada"}

## `db`: volumen base del sonido. `tono`: cuánto se desafina al azar cada vez
## (cero en lo que se cuenta o se aprende: las campanadas y la hora van clavadas).
## `grupo`: qué interruptor de volumen le suma.
const AJUSTES_NOCHE := {
	"campanada_chica":   {"db":  0.0, "tono": 0.0,  "grupo": "campanas"},
	"campanada_mediana": {"db":  0.0, "tono": 0.0,  "grupo": "campanas"},
	"campanada_grande":  {"db":  0.0, "tono": 0.0,  "grupo": "campanas"},
	"hora":              {"db":  1.0, "tono": 0.0,  "grupo": "campanas"},
	"alba":              {"db": -1.0, "tono": 0.0,  "grupo": "campanas"},
	"esquila_carga":     {"db": -7.0, "tono": 0.02, "grupo": "esquila"},
	"esquila_armada":    {"db": -3.0, "tono": 0.0,  "grupo": "esquila"},
	"cera_cae":          {"db": -6.0, "tono": 0.03, "grupo": "vela"},
	"vela_enciende":     {"db": -6.0, "tono": 0.0,  "grupo": "vela"},
	"vela_baja":         {"db": -8.0, "tono": 0.02, "grupo": "vela"},
	"vela_apagada":      {"db": -3.0, "tono": 0.0,  "grupo": "vela"},
}
## Sonidos de reproductor propio.
const PROPIOS_NOCHE: Array[String] = ["alba", "hora"]
## Los de la rueda de campanas y esquilas, y los de la rueda de la vela.
const RUEDA_CAMPANAS := 8
const RUEDA_VELA := 2
const TONO_MIN := 0.2
const TONO_MAX := 4.0
const OIDOS_MAX := 32

## Con true, reproducir no hace nada (la portada: la mesa juega sola y en silencio).
var mudo := false
var toque_mediano_s := 8.0
var toque_grande_s := 20.0
## Se suman al volumen de su grupo (dB; 0 = como salen).
var campanas_db := 0.0
var esquila_db := 0.0
var vela_db := 0.0
## Los 32 últimos nombres que SONARON de verdad (ya cambiados).
var oidos: PackedStringArray = []

var _nuevos: Dictionary = {}
var _propios_noche: Dictionary = {}
var _rueda_campanas: Array[AudioStreamPlayer] = []
var _rueda_vela: Array[AudioStreamPlayer] = []
var _sig_campana := 0
var _sig_vela := 0
## La cola de campanadas de la hora que suena: cuántas faltan, cada cuánto y
## cuánto falta para la siguiente. Va con un contador en _process, sin nodos Timer.
var _cola_pendientes := 0
var _cola_separacion := 0.9
var _cola_espera := 0.0
## En pausa: ni cola ni sonidos nuevos, y lo que sonaba, parado donde iba.
var _pausado := false

func _ready() -> void:
	super()
	for nombre in NUEVOS:
		var ruta := RUTA_NOCHE % nombre
		if ResourceLoader.exists(ruta):
			_nuevos[nombre] = load(ruta)
		else:
			push_warning("Falta %s. Se genera con: python cripta3d/una_noche/herramientas/sonidos_noche.py" % ruta)
	for nombre in PROPIOS_NOCHE:
		_propios_noche[nombre] = _nuevo_reproductor()
	for _i in RUEDA_CAMPANAS:
		_rueda_campanas.append(_nuevo_reproductor())
	for _i in RUEDA_VELA:
		_rueda_vela.append(_nuevo_reproductor())

func _nuevo_reproductor() -> AudioStreamPlayer:
	var v := AudioStreamPlayer.new()
	v.bus = BUS
	add_child(v)
	return v

## MISMA firma que el padre.
func reproducir(nombre: String, tono_extra: float = 1.0) -> void:
	if mudo or _pausado:
		return
	if nombre in CALLADOS:
		return
	var real: String = CAMBIOS.get(nombre, nombre)
	if real in NUEVOS:
		_sonar_nuevo(real, tono_extra)
		return
	# Lo de siempre: solo se apunta si el padre tiene el sonido y va a sonar.
	if not _streams.has(real):
		return
	super(real, tono_extra)
	_apuntar(real)

func _sonar_nuevo(nombre: String, tono_extra: float) -> void:
	var stream: AudioStream = _nuevos.get(nombre)
	if stream == null:
		return
	var ajuste: Dictionary = AJUSTES_NOCHE[nombre]
	var v: AudioStreamPlayer = _propios_noche.get(nombre)
	if v == null:
		if String(ajuste["grupo"]) == "vela":
			v = _rueda_vela[_sig_vela]
			_sig_vela = (_sig_vela + 1) % _rueda_vela.size()
		else:
			v = _rueda_campanas[_sig_campana]
			_sig_campana = (_sig_campana + 1) % _rueda_campanas.size()
	var extra := 0.0
	match String(ajuste["grupo"]):
		"campanas":
			extra = campanas_db
		"esquila":
			extra = esquila_db
		_:
			extra = vela_db
	if is_nan(tono_extra) or is_inf(tono_extra):
		tono_extra = 1.0
	var tono := float(ajuste["tono"])
	var base := 1.0 if tono <= 0.0 else _rng.randf_range(1.0 - tono, 1.0 + tono)
	v.stream = stream
	v.volume_db = float(ajuste["db"]) + extra
	v.pitch_scale = clampf(base * clampf(tono_extra, TONO_MIN, TONO_MAX), TONO_MIN, TONO_MAX)
	v.play()
	_apuntar(nombre)

func _apuntar(nombre: String) -> void:
	oidos.append(nombre)
	while oidos.size() > OIDOS_MAX:
		oidos.remove_at(0)

## Chica por debajo de `toque_mediano_s`, mediana por debajo de `toque_grande_s`,
## grande desde ahí.
func campanada(segundos: float) -> void:
	if segundos < toque_mediano_s:
		reproducir("campanada_chica")
	elif segundos < toque_grande_s:
		reproducir("campanada_mediana")
	else:
		reproducir("campanada_grande")

## El golpe grave de la hora y después `n` campanadas medianas, una cada
## `separacion` segundos (la primera, pasada la primera separación). Una llamada
## nueva corta la cola de la anterior.
func dar_hora(n: int, separacion: float = 0.9) -> void:
	callar_campanadas()
	reproducir("hora")
	if n <= 0:
		return
	_cola_pendientes = n
	_cola_separacion = maxf(separacion, 0.05)
	_cola_espera = _cola_separacion

## Corta la cola de campanadas por sonar (lo que ya suena, se queda).
func callar_campanadas() -> void:
	_cola_pendientes = 0

## Corta la hora que se está dando: su cola y su golpe, que puede seguir
## sonando. Es lo que hace el alba con la hora de antes.
func callar_hora() -> void:
	callar_campanadas()
	var v: AudioStreamPlayer = _propios_noche.get("hora")
	if v != null:
		v.stop()

## Calla TODO: la cola y lo que está sonando, de aquí y de la mesa. Es lo que
## pasa al volver a la portada. Si estaba en pausa, la quita.
func callar_todo() -> void:
	_cola_pendientes = 0
	_pausado = false
	set_process(true)
	for v in _reproductores():
		v.stream_paused = false
		v.stop()

## La pausa: la cola se queda donde está y lo que suena se para donde va; al
## quitarla, sigue todo desde ahí. En pausa, `reproducir` no hace nada.
func pausar(si: bool) -> void:
	if si == _pausado:
		return
	_pausado = si
	set_process(not si)
	for v in _reproductores():
		v.stream_paused = si

func en_pausa() -> bool:
	return _pausado

## Las campanadas que faltan por dar de la hora que suena.
func campanadas_por_dar() -> int:
	return _cola_pendientes

## Cuántos reproductores están sonando ahora mismo (sin contar los pausados).
func sonando() -> int:
	var n := 0
	for v in _reproductores():
		if v.playing and not v.stream_paused:
			n += 1
	return n

func _reproductores() -> Array[AudioStreamPlayer]:
	var lista: Array[AudioStreamPlayer] = []
	for hijo in get_children():
		var v := hijo as AudioStreamPlayer
		if v != null:
			lista.append(v)
	return lista

func _process(delta: float) -> void:
	if _pausado or _cola_pendientes <= 0:
		return
	_cola_espera -= delta
	while _cola_espera <= 0.0 and _cola_pendientes > 0:
		reproducir("campanada_mediana")
		_cola_pendientes -= 1
		_cola_espera += _cola_separacion
