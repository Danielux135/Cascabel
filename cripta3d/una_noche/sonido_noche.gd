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
##
## EL SONIDO DE CRIPTA, «LA CAMPANA» (paso 2 de la propuesta de sonido, 11-dic). Con
## `cripta` (`[sonido] cripta` de numeros.cfg) suena lo que enseña la campana:
##   * el golpe de carga («carga») en vez del tintín de carga, que se retira;
##   * la LLAMADA: la campana lista repite el tintín de armarse, más flojo
##     (`llamada_db`), cada `llamada_cada_s`; calla con la bola en el saque y, con
##     `llamada_arriba` en false, con la bola arriba. Se pregunta cada fotograma
##     (`mirar_campana`): no se enciende y se olvida;
##   * la soga que se tensa, el raíl fallado, el chorro de cascabeles medio segundo
##     después de la campanada (`chorro`), los granos del repique que crece
##     (`repique`), el pozo en vez del «drenaje» de la mesa y el derrame en su talla
##     (`derrame`);
##   * EL AGACHE: mientras arranca una campanada, los golpes de la mesa bajan
##     `agache_db` (por volumen, sin efectos).
## Los niveles de estos son los de la mezcla del borrador (`AJUSTES_CRIPTA`), más
## `ensena_db` en lo que enseña. Lo aprendido (carga, tintín, soga, campanadas) y lo
## que informa por su talla (chorro, pozo, derrame, raíl fallado) suena igual cada
## vez; solo los granos del repique varían de tono. Con `cripta` en false TODO suena
## como el 7-dic: ninguno de estos suena y los demás interruptores de cripta no hacen
## nada. Los wav salen de `herramientas/sonidos_cripta.py`.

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
## LOS DE CRIPTA (paso 2, la campana). Solo suenan con `cripta`.
const CRIPTA: Array[String] = ["carga", "soga_tensa", "rail_fallado", "chorro_chico",
	"chorro_mediano", "chorro_grande", "repique_1", "repique_2", "repique_3", "repique_4",
	"repique_5", "pozo", "derrame_chico", "derrame_mediano", "derrame_grande"]
## Con `cripta`, lo que la mesa pide con un nombre y aquí suena con otro: perder la
## bola es el pozo (la mesa lo pide al drenar, como «drenaje»).
const CAMBIOS_CRIPTA := {"drenaje": "pozo"}
## `db`: el pico que el borrador le daba en su mezcla, más 3 (los wav van a -3 dBFS):
## así suena en el juego como sonaba en el borrador (la tabla de
## `noche_11dic/sonido/prep/tabla_sonidos.md`, columna «pico del borrador»).
## `tono`: lo que se desafina al azar (cero en lo que se aprende o informa; el
## repique, ±5 %, lo que le ponía el borrador C). `grupo`: «ensena» suma `ensena_db`;
## «repique», nada.
const AJUSTES_CRIPTA := {
	"carga":           {"db":  -8.7, "tono": 0.0,  "grupo": "ensena"},
	"soga_tensa":      {"db": -10.0, "tono": 0.0,  "grupo": "ensena"},
	"rail_fallado":    {"db": -10.2, "tono": 0.0,  "grupo": "ensena"},
	"chorro_chico":    {"db":  -7.5, "tono": 0.0,  "grupo": "ensena"},
	"chorro_mediano":  {"db":  -7.5, "tono": 0.0,  "grupo": "ensena"},
	"chorro_grande":   {"db":  -7.5, "tono": 0.0,  "grupo": "ensena"},
	"pozo":            {"db":  -4.5, "tono": 0.0,  "grupo": "ensena"},
	"derrame_chico":   {"db": -11.0, "tono": 0.0,  "grupo": "ensena"},
	"derrame_mediano": {"db": -11.0, "tono": 0.0,  "grupo": "ensena"},
	"derrame_grande":  {"db": -11.0, "tono": 0.0,  "grupo": "ensena"},
	"repique_1":       {"db": -24.0, "tono": 0.05, "grupo": "repique"},
	"repique_2":       {"db": -22.0, "tono": 0.05, "grupo": "repique"},
	"repique_3":       {"db": -21.0, "tono": 0.05, "grupo": "repique"},
	"repique_4":       {"db": -20.0, "tono": 0.05, "grupo": "repique"},
	"repique_5":       {"db": -19.0, "tono": 0.05, "grupo": "repique"},
}
## EL REPIQUE QUE CRECE: cada golpe que suma lleva encima 1 grano, y uno más al pasar
## de cada corte del repique que se lleva (los del borrador A, `campana_manda.py`,
## `granos()`): 1 hasta 1500, 2 hasta 3000, 3 hasta 5000, 4 hasta 8000 y 5 desde ahí.
const REPIQUE_CORTES: Array[float] = [1500.0, 3000.0, 5000.0, 8000.0]
## Lo que pasa, como poco, entre dos tandas de granos (s): el borrador A no ponía
## granos encima de un golpe si los anteriores sonaron hace menos de esto.
const REPIQUE_HUECO_S := 0.25
## EL DERRAME, en su talla. El borrador A le daba `clip(round(perdido / 600), 2, 8)`
## granos; aquí hay tres ficheros (3, 6 y 8 granos) y cada uno se lleva los que le
## caen más cerca: chico por debajo de 2700 de repique perdido (hasta 4 granos),
## mediano por debajo de 4500 (5 a 7) y grande desde ahí (8). Por debajo de 300 no
## suena: el borrador tampoco lo ponía.
const DERRAME_MIN := 300.0
const DERRAME_MEDIANO := 2700.0
const DERRAME_GRANDE := 4500.0
## El chorro de cascabeles va este rato después de la campanada (s).
const CHORRO_TRAS_S := 0.5
## EL AGACHE de los golpes de la mesa al arrancar una campanada: `agache_db` entero
## durante `AGACHE_S` y, en `AGACHE_VUELTA_S` más, de vuelta a cero en línea recta.
## Elegidos aquí, sin oírlos.
const AGACHE_S := 0.4
const AGACHE_VUELTA_S := 0.4
const CAMPANADAS: Array[String] = ["campanada_chica", "campanada_mediana", "campanada_grande"]
## Voces propias de lo de cripta: lo que enseña no le quita la voz a una campanada, ni
## los granos del repique a lo que enseña.
const RUEDA_ENSENA := 4
const RUEDA_REPIQUE := 4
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
## `[sonido]` de numeros.cfg, lo de cripta. De serie, como el 7-dic (`cripta` en
## false); el juego los pone desde el fichero.
var cripta := false
var llamada_cada_s := 8.0
var llamada_db := -6.0
var llamada_arriba := true
var latido_en_saque := true
var ensena_db := 0.0
var agache_db := -8.0
## Cuántas llamadas ha dado (las repeticiones del tintín, no el primero). Para las sondas.
var llamadas := 0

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
# --- lo de cripta
var _cripta: Dictionary = {}
var _rueda_ensena: Array[AudioStreamPlayer] = []
var _rueda_repique: Array[AudioStreamPlayer] = []
var _sig_ensena := 0
var _sig_repique := 0
## El nombre de cada sonido de la mesa, por su flujo (para el agache).
var _nombre_de_flujo: Dictionary = {}
## El reloj de este nodo (s, sin contar la pausa): lo usa el hueco del repique.
var _reloj := 0.0
## Cuándo sonaron los últimos granos (−1: nunca).
var _t_granos := -1.0
## La llamada: lo que lleva la campana lista sin callar desde el último tintín.
var _t_llamada := 0.0
## El chorro que espera su medio segundo ("" ninguno) y lo que le falta.
var _chorro_pendiente := ""
var _chorro_espera := 0.0
## Lo que lleva el agache (s); −1 si no hay.
var _t_agache := -1.0

func _ready() -> void:
	super()
	for nombre in NUEVOS:
		var ruta := RUTA_NOCHE % nombre
		if ResourceLoader.exists(ruta):
			_nuevos[nombre] = load(ruta)
		else:
			push_warning("Falta %s. Se genera con: python cripta3d/una_noche/herramientas/sonidos_noche.py" % ruta)
	for nombre in CRIPTA:
		var ruta := RUTA_NOCHE % nombre
		if ResourceLoader.exists(ruta):
			_cripta[nombre] = load(ruta)
		else:
			push_warning("Falta %s. Se genera con: python cripta3d/una_noche/herramientas/sonidos_cripta.py" % ruta)
	for nombre: String in _streams:
		_nombre_de_flujo[_streams[nombre]] = nombre
	for nombre in PROPIOS_NOCHE:
		_propios_noche[nombre] = _nuevo_reproductor()
	for _i in RUEDA_CAMPANAS:
		_rueda_campanas.append(_nuevo_reproductor())
	for _i in RUEDA_VELA:
		_rueda_vela.append(_nuevo_reproductor())
	for _i in RUEDA_ENSENA:
		_rueda_ensena.append(_nuevo_reproductor())
	for _i in RUEDA_REPIQUE:
		_rueda_repique.append(_nuevo_reproductor())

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
	if cripta:
		real = CAMBIOS_CRIPTA.get(real, real)
	if real in NUEVOS:
		_sonar_nuevo(real, tono_extra)
		return
	if real in CRIPTA:
		# Sin `cripta`, nada de lo nuevo suena. Con él, lo de cripta no lleva
		# `tono_extra`: lo que se aprende suena igual cada vez.
		if cripta:
			_sonar_cripta(real)
		return
	# Lo de siempre: solo se apunta si el padre tiene el sonido y va a sonar.
	if not _streams.has(real):
		return
	super(real, tono_extra)
	_apuntar(real)
	# Un golpe de la mesa que empieza mientras arranca una campanada, también agachado.
	if _t_agache >= 0.0:
		_agachar_mesa()

func _sonar_cripta(nombre: String) -> void:
	var stream: AudioStream = _cripta.get(nombre)
	if stream == null:
		return
	var ajuste: Dictionary = AJUSTES_CRIPTA[nombre]
	var v: AudioStreamPlayer = null
	var extra := 0.0
	if String(ajuste["grupo"]) == "repique":
		v = _rueda_repique[_sig_repique]
		_sig_repique = (_sig_repique + 1) % _rueda_repique.size()
	else:
		v = _rueda_ensena[_sig_ensena]
		_sig_ensena = (_sig_ensena + 1) % _rueda_ensena.size()
		extra = ensena_db
	var tono := float(ajuste["tono"])
	v.stream = stream
	v.volume_db = float(ajuste["db"]) + extra
	v.pitch_scale = 1.0 if tono <= 0.0 else _rng.randf_range(1.0 - tono, 1.0 + tono)
	v.play()
	_apuntar(nombre)

func _sonar_nuevo(nombre: String, tono_extra: float, mas_db: float = 0.0) -> void:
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
	v.volume_db = float(ajuste["db"]) + extra + mas_db
	v.pitch_scale = clampf(base * clampf(tono_extra, TONO_MIN, TONO_MAX), TONO_MIN, TONO_MAX)
	v.play()
	_apuntar(nombre)
	# Con `cripta`, una campanada que arranca agacha los golpes de la mesa.
	if cripta and nombre in CAMPANADAS:
		_t_agache = 0.0
		_agachar_mesa()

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

## La talla de un toque por los segundos de vela que da: los mismos cortes que la
## campanada («chico», «mediano», «grande»).
func talla(segundos: float) -> String:
	if segundos < toque_mediano_s:
		return "chico"
	if segundos < toque_grande_s:
		return "mediano"
	return "grande"

## CRIPTA · LA VELA GANA: el chorro de cascabeles de la talla del toque, `CHORRO_TRAS_S`
## después (de la campanada que lo acompaña). Sin segundos ganados, nada. Otro chorro
## antes de que suene este lo sustituye.
func chorro(segundos: float) -> void:
	if not cripta or mudo or _pausado or not (segundos > 0.0):
		return
	_chorro_pendiente = "chorro_" + talla(segundos)
	_chorro_espera = CHORRO_TRAS_S

## El chorro que espera su medio segundo ("" ninguno).
func chorro_pendiente() -> String:
	return _chorro_pendiente

## CRIPTA · EL REPIQUE CRECE: los granos que lleva encima un golpe que suma, por el
## repique que se lleva ahora (`REPIQUE_CORTES`). Si los anteriores sonaron hace menos
## de `REPIQUE_HUECO_S`, este golpe va sin granos.
func repique(llevado: float) -> void:
	if not cripta or mudo or _pausado:
		return
	if _t_granos >= 0.0 and _reloj - _t_granos < REPIQUE_HUECO_S - 1.0e-6:
		return
	_t_granos = _reloj
	reproducir("repique_%d" % granos_de(llevado))

## Los granos (1 a 5) que lleva encima un golpe con `llevado` de repique.
static func granos_de(llevado: float) -> int:
	var n := 1
	for c in REPIQUE_CORTES:
		if llevado > c:
			n += 1
	return n

## CRIPTA · EL REPIQUE SE DERRAMA: el derrame de la talla de lo perdido.
func derrame(perdido: float) -> void:
	if not cripta or not (perdido >= DERRAME_MIN):
		return
	reproducir("derrame_" + talla_derrame(perdido))

static func talla_derrame(perdido: float) -> String:
	if perdido < DERRAME_MEDIANO:
		return "chico"
	if perdido < DERRAME_GRANDE:
		return "mediano"
	return "grande"

## CRIPTA · LA LLAMADA. Se pregunta CADA FOTOGRAMA con cómo está la noche: `lista`, la
## campana armada esperando un toque; `en_saque`, la bola esperando en el carril o
## subiendo por el CAMPANARIO; `arriba`, la bola en el piso de arriba. Mientras está
## lista y no calla, cada `llamada_cada_s` suena el tintín de armarse, `llamada_db` más
## flojo. Lo que calla la pone a cero: tras callar, la siguiente llega `llamada_cada_s`
## después. En pausa no cuenta.
func mirar_campana(lista: bool, en_saque: bool, arriba: bool, delta: float) -> void:
	if _pausado:
		return
	if not cripta or mudo or llamada_cada_s <= 0.0 or not lista or en_saque \
			or (arriba and not llamada_arriba):
		_t_llamada = 0.0
		return
	_t_llamada += delta
	if _t_llamada >= llamada_cada_s - 1.0e-6:
		_t_llamada = 0.0
		llamadas += 1
		_sonar_nuevo("esquila_armada", 1.0, llamada_db)

## CRIPTA · ¿Calla el latido de la vela baja? Con `latido_en_saque` en false, mientras
## la bola está en el saque (ahí la vela no arde). Sin `cripta`, nunca.
func latido_calla(en_saque: bool) -> bool:
	return cripta and not latido_en_saque and en_saque

## Lo que se le suma ahora a los golpes de la mesa por el agache (dB, 0 o menos).
func agache_ahora() -> float:
	if _t_agache < 0.0:
		return 0.0
	if _t_agache <= AGACHE_S:
		return agache_db
	return lerpf(agache_db, 0.0, clampf((_t_agache - AGACHE_S) / AGACHE_VUELTA_S, 0.0, 1.0))

## Pone a cada voz de la mesa que suena su volumen de siempre más el agache de ahora.
## (Cuando la mesa tenga golpes de cripta, MESA los agacha aquí también.)
func _agachar_mesa() -> void:
	var a := agache_ahora()
	var de_la_mesa: Array[AudioStreamPlayer] = []
	de_la_mesa.append_array(_voces)
	for p: AudioStreamPlayer in _propias.values():
		de_la_mesa.append(p)
	for v in de_la_mesa:
		if v.stream == null:
			continue
		var nombre: String = _nombre_de_flujo.get(v.stream, "")
		if nombre == "":
			continue
		v.volume_db = float((AJUSTES.get(nombre, {}) as Dictionary).get("db", 0.0)) + a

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
	# Y lo de cripta que esperaba: el chorro, la cuenta de la llamada y el agache.
	_chorro_pendiente = ""
	_t_llamada = 0.0
	_t_granos = -1.0
	if _t_agache >= 0.0:
		_t_agache = -1.0
		_agachar_mesa()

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
	if _pausado:
		return
	_reloj += delta
	# El agache corre y, al acabar, devuelve los golpes de la mesa a su volumen.
	if _t_agache >= 0.0:
		_t_agache += delta
		if _t_agache > AGACHE_S + AGACHE_VUELTA_S:
			_t_agache = -1.0
		_agachar_mesa()
	# El chorro, a su medio segundo.
	if _chorro_pendiente != "":
		_chorro_espera -= delta
		if _chorro_espera <= 1.0e-6:
			var c := _chorro_pendiente
			_chorro_pendiente = ""
			reproducir(c)
	if _cola_pendientes <= 0:
		return
	_cola_espera -= delta
	while _cola_espera <= 0.0 and _cola_pendientes > 0:
		reproducir("campanada_mediana")
		_cola_pendientes -= 1
		_cola_espera += _cola_separacion
