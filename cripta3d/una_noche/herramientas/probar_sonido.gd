extends SceneTree

## LA SONDA DEL SONIDO DE «UNA NOCHE».
##
## Crea un SonidoNoche en la raíz, deja pasar un par de fotogramas y comprueba:
##   * los once wav cargan y duran lo previsto (±10 %);
##   * qué suena y qué no (los CALLADOS, los CAMBIOS, lo de la base, el mudo);
##   * que campanada(5), (10) y (25) eligen chica, mediana y grande;
##   * que dar_hora(3) da «hora» y tres medianas en unos 2,7 s, y que una segunda
##     dar_hora corta la cola de la primera;
##   * que callar_hora corta la cola y el golpe, que callar_todo para todos los
##     reproductores, y que pausar deja la cola quieta y la sigue al quitarla;
##   * los volúmenes, el tono limitado y la memoria de 32 nombres.
## Todo eso, con `cripta` en false (de serie: el sonido del 7-dic). Y después, EL SONIDO
## DE CRIPTA (paso 2, la campana; `_cripta()`):
##   * los quince wav de cripta cargan y duran lo previsto, y en `sonido/` no hay un wav
##     que no se use ni falta uno que se use;
##   * sin `cripta` no suena nada de lo nuevo, ni la llamada, ni el agache, ni el pozo;
##   * con él, cada suceso suena con su nombre y nada más; lo aprendido no varía de tono
##     y los granos sí (±5 %);
##   * la llamada repite a su intervalo, calla en el saque, arriba según el interruptor,
##     sin campana lista, con 0, en pausa y con mudo;
##   * el agache baja los golpes de la mesa y vuelve;
##   * el chorro, a su medio segundo y en su talla; los granos, por sus cortes y su hueco;
##     el derrame, por sus tallas;
##   * cada interruptor de `[sonido]` en los dos sentidos;
##   * y al volver a `cripta` en false, lo del 7-dic tal cual.
##
##     python cripta3d/herramientas/godot3d.py guion res://cripta3d/una_noche/herramientas/probar_sonido.gd --tiempo 300 --lineas 0
##
## Imprime una línea por fallo y, al final, «probar_sonido: N comprobaciones, F fallos».

const SonidoNoche := preload("res://cripta3d/una_noche/sonido_noche.gd")
const NodoSonido := preload("res://render/nodo_sonido.gd")

## Duración prevista de cada wav, en segundos: [mínimo, máximo] (alba: «4–5 s»).
const DURACIONES := {
	"campanada_chica": [1.5, 1.5], "campanada_mediana": [2.5, 2.5],
	"campanada_grande": [4.0, 4.0], "hora": [1.2, 1.2], "alba": [4.0, 5.0],
	"esquila_carga": [0.25, 0.25], "esquila_armada": [0.8, 0.8], "cera_cae": [0.4, 0.4],
	"vela_enciende": [0.6, 0.6], "vela_baja": [0.5, 0.5], "vela_apagada": [1.2, 1.2],
}

## Lo que duran los de cripta (s), medido en lo que saca `sonidos_cripta.py`.
const DURACIONES_CRIPTA := {
	"carga": 1.550, "soga_tensa": 0.903, "rail_fallado": 1.650, "chorro_chico": 2.014,
	"chorro_mediano": 2.278, "chorro_grande": 2.806, "repique_1": 0.285, "repique_2": 0.304,
	"repique_3": 0.389, "repique_4": 0.369, "repique_5": 0.383, "pozo": 2.050,
	"derrame_chico": 1.360, "derrame_mediano": 1.600, "derrame_grande": 1.760,
}
## El nivel de cada uno en el juego (dB), escrito aquí A MANO: el «pico del borrador» de
## `noche_11dic/sonido/prep/tabla_sonidos.md` más 3 (los wav van a -3 dBFS). Si alguien
## cambia `AJUSTES_CRIPTA`, esto no se mueve con él y la comprobación lo dice.
const NIVELES_CRIPTA := {
	"carga": -8.7, "soga_tensa": -10.0, "rail_fallado": -10.2, "chorro_chico": -7.5,
	"chorro_mediano": -7.5, "chorro_grande": -7.5, "repique_1": -24.0, "repique_2": -22.0,
	"repique_3": -21.0, "repique_4": -20.0, "repique_5": -19.0, "pozo": -4.5,
	"derrame_chico": -11.0, "derrame_mediano": -11.0, "derrame_grande": -11.0,
}
## Los de cripta que no son granos: lo que enseña, que no varía de tono y suma `ensena_db`.
const ENSENA := ["carga", "soga_tensa", "rail_fallado", "chorro_chico", "chorro_mediano",
	"chorro_grande", "pozo", "derrame_chico", "derrame_mediano", "derrame_grande"]
const GRANOS := ["repique_1", "repique_2", "repique_3", "repique_4", "repique_5"]
## Los sonidos de siempre que se oyen igual con y sin cripta (todos menos «drenaje»).
const DE_SIEMPRE := ["bumper", "target", "banco", "atrapar", "flipper", "rampa_entrada",
	"rampa_salida", "rampa_fallada", "caida", "platillo", "ataque", "muerte"]

var _s: Node = null
var _n := 0
var _fallos := 0

func _initialize() -> void:
	_s = SonidoNoche.new()
	root.add_child(_s)
	await process_frame
	await process_frame
	await _todo()
	print("probar_sonido: %d comprobaciones, %d fallos" % [_n, _fallos])
	quit(1 if _fallos > 0 else 0)

func _comprobar(nombre: String, bien: bool, detalle: String = "") -> void:
	_n += 1
	if not bien:
		_fallos += 1
		print("FALLO · %s%s" % [nombre, (" · " + detalle) if detalle != "" else ""])

## Espera `segundos` de juego y devuelve lo que pasó: [[tiempo, nombre], ...] de
## cada sonido que apareció en `oidos` desde el índice `desde` (-1: desde ahora).
func _esperar(segundos: float, desde: int = -1) -> Array:
	var visto: int = _s.oidos.size() if desde < 0 else desde
	var hechos: Array = []
	var t := 0.0
	while t < segundos:
		await process_frame
		t += root.get_process_delta_time()
		while visto < _s.oidos.size():
			hechos.append([t, _s.oidos[visto]])
			visto += 1
	return hechos

func _vacio() -> void:
	_s.oidos = PackedStringArray()

## Los reproductores del sonido que están sonando (pausados o no) y los pausados.
func _sonando_de_verdad() -> int:
	var n := 0
	for hijo in _s.get_children():
		var v := hijo as AudioStreamPlayer
		if v != null and v.playing:
			n += 1
	return n

func _pausados() -> int:
	var n := 0
	for hijo in _s.get_children():
		var v := hijo as AudioStreamPlayer
		if v != null and v.stream_paused:
			n += 1
	return n

func _ultimo() -> String:
	return _s.oidos[_s.oidos.size() - 1] if _s.oidos.size() > 0 else ""

func _todo() -> void:
	# --- los once cargan y duran lo previsto
	_comprobar("hay once sonidos nuevos", SonidoNoche.NUEVOS.size() == 11, str(SonidoNoche.NUEVOS.size()))
	for nombre in SonidoNoche.NUEVOS:
		var st: AudioStream = _s._nuevos.get(nombre)
		_comprobar("carga %s" % nombre, st != null)
		if st == null:
			continue
		var dur: float = st.get_length()
		var rango: Array = DURACIONES[nombre]
		var ok: bool = dur >= float(rango[0]) * 0.9 and dur <= float(rango[1]) * 1.1
		_comprobar("dura lo previsto %s" % nombre, ok, "%.3f s, previsto %.2f–%.2f" % [dur, rango[0], rango[1]])
	_comprobar("los once tienen voz: alba y hora propios, rueda de 6 o más, vela 2",
		_s._propios_noche.has("alba") and _s._propios_noche.has("hora")
		and _s._rueda_campanas.size() >= 6 and _s._rueda_vela.size() >= 2,
		"campanas %d, vela %d" % [_s._rueda_campanas.size(), _s._rueda_vela.size()])

	# --- los CALLADOS no suenan
	_vacio()
	for nombre in SonidoNoche.CALLADOS:
		_s.reproducir(nombre)
	_comprobar("combo, salvaguarda, reloj y rampa_fuerte NO suenan", _s.oidos.size() == 0, str(_s.oidos))

	# --- los CAMBIOS suenan como el nuevo
	_vacio()
	_s.reproducir("atrasar")
	_comprobar("atrasar suena como esquila_armada", _s.oidos.size() == 1 and _ultimo() == "esquila_armada", str(_s.oidos))

	# --- lo de la base pasa a la base
	_vacio()
	_s.reproducir("bumper")
	_comprobar("bumper pasa a la base", _s.oidos.size() == 1 and _ultimo() == "bumper", str(_s.oidos))
	_vacio()
	_s.reproducir("flipper")
	_s.reproducir("rampa_salida")
	_comprobar("flipper y rampa_salida pasan a la base", str(_s.oidos) == str(PackedStringArray(["flipper", "rampa_salida"])), str(_s.oidos))
	_vacio()
	_s.reproducir("no_existe_este_sonido")
	_comprobar("un nombre desconocido no suena", _s.oidos.size() == 0, str(_s.oidos))

	# --- mudo
	_vacio()
	_s.mudo = true
	for nombre in SonidoNoche.NUEVOS:
		_s.reproducir(nombre)
	_s.reproducir("bumper")
	_s.reproducir("atrasar")
	_s.campanada(30.0)
	_s.dar_hora(2)
	await _esperar(2.0)
	_comprobar("con mudo = true nada suena", _s.oidos.size() == 0, str(_s.oidos))
	_s.mudo = false
	_s.callar_campanadas()

	# --- campanada(segundos) elige el tamaño
	_vacio()
	_s.campanada(5.0)
	_s.campanada(10.0)
	_s.campanada(25.0)
	_comprobar("campanada(5), (10) y (25): chica, mediana y grande",
		str(_s.oidos) == str(PackedStringArray(["campanada_chica", "campanada_mediana", "campanada_grande"])), str(_s.oidos))
	_vacio()
	_s.campanada(7.99)
	_s.campanada(8.0)
	_s.campanada(19.99)
	_s.campanada(20.0)
	_comprobar("los cortes: 7,99 chica · 8 mediana · 19,99 mediana · 20 grande",
		str(_s.oidos) == str(PackedStringArray(["campanada_chica", "campanada_mediana", "campanada_mediana", "campanada_grande"])), str(_s.oidos))
	_s.toque_mediano_s = 3.0
	_s.toque_grande_s = 6.0
	_vacio()
	_s.campanada(2.0)
	_s.campanada(4.0)
	_s.campanada(7.0)
	_comprobar("los cortes se pueden cambiar",
		str(_s.oidos) == str(PackedStringArray(["campanada_chica", "campanada_mediana", "campanada_grande"])), str(_s.oidos))
	_s.toque_mediano_s = 8.0
	_s.toque_grande_s = 20.0

	# --- dar_hora(3): «hora» y tres medianas en unos 2,7 s
	_vacio()
	_s.dar_hora(3)
	var hechos: Array = await _esperar(3.6, 0)
	var nombres: PackedStringArray = PackedStringArray()
	for h in hechos:
		nombres.append(h[1])
	_comprobar("dar_hora(3): «hora» y tres campanadas medianas",
		str(nombres) == str(PackedStringArray(["hora", "campanada_mediana", "campanada_mediana", "campanada_mediana"])), str(nombres))
	if hechos.size() == 4:
		_comprobar("la hora suena al momento", float(hechos[0][0]) < 0.1, "%.2f s" % hechos[0][0])
		var ultima: float = hechos[3][0]
		_comprobar("la tercera campanada llega hacia los 2,7 s", absf(ultima - 2.7) < 0.15, "%.2f s" % ultima)
		_comprobar("separadas unos 0,9 s",
			absf(float(hechos[2][0]) - float(hechos[1][0]) - 0.9) < 0.1 and absf(float(hechos[3][0]) - float(hechos[2][0]) - 0.9) < 0.1,
			"%.2f %.2f %.2f" % [hechos[1][0], hechos[2][0], hechos[3][0]])
	else:
		_comprobar("dar_hora(3): cuatro sonidos con su tiempo", false, str(hechos.size()))

	# --- una segunda dar_hora corta la primera
	_vacio()
	_s.dar_hora(3)
	var antes: Array = await _esperar(1.0, 0)           # suena la hora y la primera campanada
	var n_antes: int = _s.oidos.size()
	_s.dar_hora(2)
	var despues: Array = await _esperar(3.0, n_antes)
	var todo := PackedStringArray()
	for h in antes:
		todo.append(h[1])
	for h in despues:
		todo.append(h[1])
	var esperado := PackedStringArray(["hora", "campanada_mediana", "hora", "campanada_mediana", "campanada_mediana"])
	_comprobar("una segunda dar_hora corta la cola de la primera", str(todo) == str(esperado), str(todo))

	# --- callar_campanadas corta la cola
	_vacio()
	_s.dar_hora(3)
	await _esperar(0.3)
	_s.callar_campanadas()
	await _esperar(3.0)
	_comprobar("callar_campanadas corta la cola (solo queda la hora)", str(_s.oidos) == str(PackedStringArray(["hora"])), str(_s.oidos))
	_vacio()
	_s.dar_hora(0)
	await _esperar(1.5)
	_comprobar("dar_hora(0): solo el golpe", str(_s.oidos) == str(PackedStringArray(["hora"])), str(_s.oidos))

	# --- callar_hora corta la cola y el golpe (el alba)
	_vacio()
	_s.dar_hora(3)
	await _esperar(0.3)
	_s.callar_hora()
	_comprobar("callar_hora para el golpe de la hora", not _s._propios_noche["hora"].playing)
	await _esperar(3.0)
	_comprobar("callar_hora corta la cola (solo queda la hora)", str(_s.oidos) == str(PackedStringArray(["hora"])), str(_s.oidos))

	# --- callar_todo: la cola y todo lo que suena (la portada)
	_vacio()
	_s.reproducir("campanada_grande")
	_s.reproducir("alba")
	_s.reproducir("cera_cae")
	_s.reproducir("bumper")
	_s.dar_hora(2)
	await _esperar(0.2)
	_s.callar_todo()
	_comprobar("callar_todo: ningún reproductor sonando", _s.sonando() == 0 and _sonando_de_verdad() == 0,
		"%d / %d" % [_s.sonando(), _sonando_de_verdad()])
	_comprobar("callar_todo: sin campanadas por dar", _s.campanadas_por_dar() == 0, str(_s.campanadas_por_dar()))
	var n_callado: int = _s.oidos.size()
	await _esperar(2.5)
	_comprobar("callar_todo: después no sale nada de la cola", _s.oidos.size() == n_callado, str(_s.oidos))

	# --- pausar: la cola se queda quieta y sigue al quitar la pausa
	_vacio()
	_s.dar_hora(2)
	await _esperar(0.3)
	_s.pausar(true)
	_s.pausar(true)
	_comprobar("en pausa", _s.en_pausa())
	_comprobar("pausar(true) pausa los reproductores", _pausados() > 0 and _s.sonando() == 0,
		"pausados %d, sonando %d" % [_pausados(), _s.sonando()])
	_s.reproducir("bumper")
	_s.reproducir("campanada_chica")
	await _esperar(2.5)
	_comprobar("en pausa no suena nada nuevo ni sale la cola", str(_s.oidos) == str(PackedStringArray(["hora"])), str(_s.oidos))
	_comprobar("en pausa la cola espera entera", _s.campanadas_por_dar() == 2, str(_s.campanadas_por_dar()))
	_s.pausar(false)
	_comprobar("al seguir tras la pausa, nada pausado", _pausados() == 0, str(_pausados()))
	var tras_pausa: Array = await _esperar(2.5, 0)
	var nombres_p := PackedStringArray()
	for h in tras_pausa:
		nombres_p.append(h[1])
	_comprobar("al seguir tras la pausa suenan las dos campanadas que faltaban",
		str(nombres_p) == str(PackedStringArray(["hora", "campanada_mediana", "campanada_mediana"])), str(nombres_p))
	if tras_pausa.size() == 3:
		_comprobar("la primera, a los 0,6 s de seguir (lo que le faltaba)", absf(float(tras_pausa[1][0]) - 0.6) < 0.1,
			"%.2f s" % tras_pausa[1][0])
	_s.dar_hora(2)
	_s.pausar(true)
	_s.callar_todo()
	_comprobar("callar_todo acaba con la pausa", not _s.en_pausa() and _pausados() == 0)

	# --- volúmenes, tono y reproductores
	_s.campanas_db = 3.0
	_s.esquila_db = -2.0
	_s.vela_db = -4.0
	_s.reproducir("campanada_chica")
	var v: AudioStreamPlayer = _s._rueda_campanas[(_s._sig_campana - 1 + _s._rueda_campanas.size()) % _s._rueda_campanas.size()]
	_comprobar("campanas_db se suma a campanada_chica", is_equal_approx(v.volume_db, 3.0), str(v.volume_db))
	_s.reproducir("esquila_carga", 1.5)
	v = _s._rueda_campanas[(_s._sig_campana - 1 + _s._rueda_campanas.size()) % _s._rueda_campanas.size()]
	_comprobar("esquila_db se suma a esquila_carga", is_equal_approx(v.volume_db, -7.0 - 2.0), str(v.volume_db))
	_comprobar("el tono_extra de la esquila sube el tono", v.pitch_scale > 1.4 and v.pitch_scale < 1.6, str(v.pitch_scale))
	_s.reproducir("esquila_carga", 99.0)
	v = _s._rueda_campanas[(_s._sig_campana - 1 + _s._rueda_campanas.size()) % _s._rueda_campanas.size()]
	_comprobar("tono_extra limitado a 4,0", v.pitch_scale <= 4.0 and v.pitch_scale >= 3.9, str(v.pitch_scale))
	_s.reproducir("esquila_carga", 0.01)
	v = _s._rueda_campanas[(_s._sig_campana - 1 + _s._rueda_campanas.size()) % _s._rueda_campanas.size()]
	_comprobar("tono_extra limitado a 0,2", v.pitch_scale >= 0.2 and v.pitch_scale <= 0.25, str(v.pitch_scale))
	_s.reproducir("cera_cae")
	v = _s._rueda_vela[(_s._sig_vela - 1 + _s._rueda_vela.size()) % _s._rueda_vela.size()]
	_comprobar("vela_db se suma a cera_cae y va por la rueda de la vela", is_equal_approx(v.volume_db, -6.0 - 4.0), str(v.volume_db))
	_s.reproducir("hora")
	_s.reproducir("alba")
	_comprobar("hora y alba van por su reproductor propio",
		_s._propios_noche["hora"].playing and _s._propios_noche["alba"].playing
		or (_s._propios_noche["hora"].stream != null and _s._propios_noche["alba"].stream != null))
	_comprobar("hora y alba tienen flujos distintos", _s._propios_noche["hora"].stream != _s._propios_noche["alba"].stream)
	_s.campanas_db = 0.0
	_s.esquila_db = 0.0
	_s.vela_db = 0.0

	# --- la memoria de 32
	_vacio()
	for i in 40:
		_s.reproducir("vela_baja" if i % 2 == 0 else "cera_cae")
	_comprobar("oidos guarda como mucho los 32 últimos", _s.oidos.size() == 32, str(_s.oidos.size()))

	# --- y todo lo demás de la mesa sigue sonando
	_vacio()
	for nombre in ["bumper", "target", "banco", "atrapar", "flipper", "rampa_entrada", "rampa_salida",
			"rampa_fallada", "caida", "platillo", "ataque", "drenaje", "muerte"]:
		_s.reproducir(nombre)
	_comprobar("los 13 sonidos de siempre que no se callan suenan", _s.oidos.size() == 13, str(_s.oidos.size()))

	await _cripta()

## Lo oído desde el último `_vacio()`, como texto, para comparar.
func _oido() -> String:
	return ",".join(_s.oidos)

## El reproductor que acaba de usar `_sonar_cripta` (el último de su rueda).
func _voz_cripta(nombre: String) -> AudioStreamPlayer:
	if nombre in GRANOS:
		return _s._rueda_repique[(_s._sig_repique - 1 + _s._rueda_repique.size()) % _s._rueda_repique.size()]
	return _s._rueda_ensena[(_s._sig_ensena - 1 + _s._rueda_ensena.size()) % _s._rueda_ensena.size()]

## `n` llamadas a `mirar_campana` con estos datos y `paso` de delta; las llamadas que dio.
func _mirar(n: int, lista: bool, en_saque: bool, arriba: bool, paso: float = 0.1) -> int:
	var antes: int = _s.llamadas
	for _i in n:
		_s.mirar_campana(lista, en_saque, arriba, paso)
	return _s.llamadas - antes

## El reproductor de la mesa que acaba de sonar (el último de la rueda del padre).
func _voz_mesa() -> AudioStreamPlayer:
	return _s._voces[(_s._siguiente - 1 + _s._voces.size()) % _s._voces.size()]

func _db_mesa(nombre: String) -> float:
	return float((NodoSonido.AJUSTES.get(nombre, {}) as Dictionary).get("db", 0.0))

## Lo del 7-dic con `cripta` en false: los de siempre, «drenaje» y el tintín que sube.
func _como_el_7dic(cuando: String) -> void:
	_vacio()
	for nombre in DE_SIEMPRE:
		_s.reproducir(nombre)
	_s.reproducir("drenaje")
	_s.reproducir("atrasar")
	_s.reproducir("esquila_carga", 1.5)
	_comprobar("%s: los de siempre, «drenaje», el tintín de armarse y el de carga suenan con su nombre" % cuando,
		_oido() == ",".join(PackedStringArray(DE_SIEMPRE + ["drenaje", "esquila_armada", "esquila_carga"])), _oido())
	_vacio()
	for nombre in SonidoNoche.CRIPTA:
		_s.reproducir(nombre)
	_s.chorro(25.0)
	_s.repique(9000.0)
	_s.derrame(9000.0)
	var dio := _mirar(200, true, false, false)
	await _esperar(0.8)
	_comprobar("%s: nada de cripta suena (ni pedido por su nombre, ni chorro, granos, derrame o llamada)" % cuando,
		_s.oidos.size() == 0 and dio == 0, "%s · llamadas %d" % [_oido(), dio])
	_s.reproducir("bumper")
	var v := _voz_mesa()
	_s.campanada(10.0)
	_comprobar("%s: una campanada no agacha la mesa" % cuando,
		_s.agache_ahora() == 0.0 and is_equal_approx(v.volume_db, _db_mesa("bumper")), "%s · %s" % [_s.agache_ahora(), v.volume_db])
	_comprobar("%s: el latido de la vela baja no calla nunca" % cuando,
		not _s.latido_calla(true) and not _s.latido_calla(false))
	_s.callar_todo()

func _cripta() -> void:
	# --- los quince cargan y duran lo previsto
	_comprobar("hay quince sonidos de cripta", SonidoNoche.CRIPTA.size() == 15, str(SonidoNoche.CRIPTA.size()))
	for nombre in SonidoNoche.CRIPTA:
		var st: AudioStream = _s._cripta.get(nombre)
		_comprobar("carga %s" % nombre, st != null)
		if st == null:
			continue
		var dur: float = st.get_length()
		var previsto: float = DURACIONES_CRIPTA[nombre]
		_comprobar("dura lo previsto %s" % nombre, absf(dur - previsto) <= previsto * 0.1, "%.3f s, previsto %.3f" % [dur, previsto])
		_comprobar("%s tiene su ajuste" % nombre, SonidoNoche.AJUSTES_CRIPTA.has(nombre))
	# En sonido/ solo lo que se usa, y todo lo que se usa está.
	var en_disco := PackedStringArray()
	for f in DirAccess.get_files_at("res://cripta3d/una_noche/sonido"):
		if f.ends_with(".wav"):
			en_disco.append(f.get_basename())
	var sobran := PackedStringArray()
	for f in en_disco:
		if not (f in SonidoNoche.NUEVOS or f in SonidoNoche.CRIPTA):
			sobran.append(f)
	var faltan := PackedStringArray()
	for f in SonidoNoche.NUEVOS + SonidoNoche.CRIPTA:
		if not (f in en_disco):
			faltan.append(f)
	_comprobar("en sonido/ no sobra ningún wav ni falta ninguno (%d)" % en_disco.size(),
		sobran.is_empty() and faltan.is_empty(), "sobran %s · faltan %s" % [sobran, faltan])
	_comprobar("lo de cripta tiene sus voces: enseña %d y granos %d" % [_s._rueda_ensena.size(), _s._rueda_repique.size()],
		_s._rueda_ensena.size() >= 3 and _s._rueda_repique.size() >= 3)

	# --- sin cripta (de serie), el 7-dic
	_comprobar("de serie, cripta = false", not _s.cripta)
	await _como_el_7dic("sin cripta")

	# --- con cripta: cada suceso con su nombre y nada más
	_s.cripta = true
	for nombre in ENSENA + GRANOS:
		_vacio()
		_s.reproducir(nombre)
		_comprobar("con cripta, «%s» suena como «%s» y nada más" % [nombre, nombre], _oido() == nombre, _oido())
	_vacio()
	_s.reproducir("drenaje")
	_comprobar("con cripta, perder la bola («drenaje») suena como el pozo y nada más", _oido() == "pozo", _oido())
	_vacio()
	_s.reproducir("atrasar")
	_s.reproducir("bumper")
	_s.reproducir("esquila_carga", 1.5)
	_comprobar("con cripta, el tintín de armarse, los golpes de la mesa (y el tintín de carga si alguien lo pide) no cambian",
		_oido() == "esquila_armada,bumper,esquila_carga", _oido())
	_vacio()
	for nombre in DE_SIEMPRE:
		_s.reproducir(nombre)
	_comprobar("con cripta, los de siempre suenan con su nombre",
		_oido() == ",".join(PackedStringArray(DE_SIEMPRE)), _oido())
	_s.callar_todo()

	# --- lo aprendido no varía de tono; los granos sí, ±5 %
	var tonos_mal := PackedStringArray()
	for nombre in ENSENA:
		for i in 6:
			_s.reproducir(nombre, 1.7)
			var v := _voz_cripta(nombre)
			if v.pitch_scale != 1.0:
				tonos_mal.append("%s %.3f" % [nombre, v.pitch_scale])
	for nombre in ["esquila_armada", "campanada_chica", "campanada_mediana", "campanada_grande", "hora"]:
		for i in 6:
			_s.reproducir(nombre)
			var v: AudioStreamPlayer = _s._propios_noche.get(nombre, _s._rueda_campanas[(_s._sig_campana - 1 + _s._rueda_campanas.size()) % _s._rueda_campanas.size()])
			if v.pitch_scale != 1.0:
				tonos_mal.append("%s %.3f" % [nombre, v.pitch_scale])
	_comprobar("lo aprendido no varía de tono (lo de cripta, aunque le pidan otro; el tintín, las campanadas y la hora)",
		tonos_mal.is_empty(), ", ".join(tonos_mal))
	var tonos := {}
	var fuera := PackedStringArray()
	for i in 30:
		_s.reproducir(GRANOS[i % 5])
		var p := _voz_cripta(GRANOS[i % 5]).pitch_scale
		tonos[snappedf(p, 0.0001)] = true
		if p < 0.95 - 1.0e-6 or p > 1.05 + 1.0e-6:
			fuera.append("%.4f" % p)
	_comprobar("los granos varían de tono, dentro de ±5 %% (%d tonos distintos en 30)" % tonos.size(),
		fuera.is_empty() and tonos.size() >= 10, ", ".join(fuera))
	_s.callar_todo()

	# --- volúmenes y ensena_db (en los dos sentidos)
	var vol_mal := PackedStringArray()
	for e in [0.0, 2.5]:
		_s.ensena_db = e
		for nombre in ENSENA + GRANOS:
			_s.reproducir(nombre)
			var quiere: float = float(NIVELES_CRIPTA[nombre]) + (e if nombre in ENSENA else 0.0)
			if not is_equal_approx(_voz_cripta(nombre).volume_db, quiere):
				vol_mal.append("%s con ensena_db %s: %s (quiere %s)" % [nombre, e, _voz_cripta(nombre).volume_db, quiere])
	_comprobar("cada uno a su nivel del borrador; ensena_db (0 y 2,5) sube lo que enseña y no los granos",
		vol_mal.is_empty(), "; ".join(vol_mal))
	_s.ensena_db = 0.0
	_s.callar_todo()

	# --- el chorro: medio segundo después, en la talla del toque
	for caso in [[5.0, "chorro_chico"], [7.99, "chorro_chico"], [8.0, "chorro_mediano"], [19.99, "chorro_mediano"],
			[20.0, "chorro_grande"], [40.0, "chorro_grande"]]:
		_vacio()
		_s.chorro(float(caso[0]))
		var h: Array = await _esperar(0.8, 0)
		_comprobar("chorro(%s): %s a los 0,5 s, y nada más" % [caso[0], caso[1]],
			h.size() == 1 and str(h[0][1]) == str(caso[1]) and absf(float(h[0][0]) - 0.5) < 0.08,
			str(h))
	_vacio()
	_s.chorro(0.0)
	_s.chorro(-3.0)
	await _esperar(0.8)
	_comprobar("chorro(0) y chorro(-3): nada", _s.oidos.size() == 0, _oido())
	_vacio()
	_s.chorro(10.0)
	await _esperar(0.2)
	_s.callar_todo()
	await _esperar(0.8)
	_comprobar("callar_todo se lleva el chorro que esperaba", _s.oidos.size() == 0 and _s.chorro_pendiente() == "", _oido())
	_vacio()
	_s.chorro(10.0)
	await _esperar(0.2)
	_s.pausar(true)
	await _esperar(1.0)
	var en_pausa: int = _s.oidos.size()
	_s.pausar(false)
	var tras: Array = await _esperar(0.6, 0)
	_comprobar("en pausa el chorro espera, y al seguir suena con lo que le faltaba (unos 0,3 s)",
		en_pausa == 0 and tras.size() == 1 and absf(float(tras[0][0]) - 0.3) < 0.08, "%d · %s" % [en_pausa, str(tras)])
	_s.callar_todo()

	# --- los granos: por sus cortes, y con su hueco
	var cortes_mal := PackedStringArray()
	for caso in [[0.0, 1], [1500.0, 1], [1500.5, 2], [3000.0, 2], [3000.5, 3], [5000.0, 3], [5000.5, 4],
			[8000.0, 4], [8000.5, 5], [1.0e6, 5]]:
		if SonidoNoche.granos_de(float(caso[0])) != int(caso[1]):
			cortes_mal.append("%s → %d (quiere %d)" % [caso[0], SonidoNoche.granos_de(float(caso[0])), caso[1]])
	_comprobar("los granos por el repique que se lleva: 1 hasta 1500, 2 hasta 3000, 3 hasta 5000, 4 hasta 8000, 5 desde ahí",
		cortes_mal.is_empty(), "; ".join(cortes_mal))
	await _esperar(0.3)
	_vacio()
	_s.repique(2000.0)
	_s.repique(9000.0)
	_comprobar("repique(2000): repique_2; otro en el mismo instante, nada (hueco de 0,25 s)", _oido() == "repique_2", _oido())
	await _esperar(0.2)
	_s.repique(9000.0)
	_comprobar("a los 0,2 s todavía nada", _oido() == "repique_2", _oido())
	await _esperar(0.1)
	_s.repique(9000.0)
	_comprobar("pasado el hueco, repique(9000): repique_5", _oido() == "repique_2,repique_5", _oido())

	# --- el derrame, por sus tallas
	_vacio()
	for p in [299.0, 300.0, 2699.0, 2700.0, 4499.0, 4500.0, 20000.0]:
		_s.derrame(p)
	_comprobar("derrame: nada por debajo de 300; chico hasta 2700, mediano hasta 4500, grande desde ahí",
		_oido() == "derrame_chico,derrame_chico,derrame_mediano,derrame_mediano,derrame_grande,derrame_grande", _oido())
	_s.callar_todo()

	# --- la llamada
	_s.llamada_cada_s = 8.0
	_s.llamada_db = -6.0
	_s.llamada_arriba = true
	_vacio()
	var a := _mirar(79, true, false, false)
	var b := _mirar(1, true, false, false)
	_comprobar("la llamada: nada en 7,9 s de campana lista, y una a los 8 s", a == 0 and b == 1 and _oido() == "esquila_armada",
		"%d, %d · %s" % [a, b, _oido()])
	var vl: AudioStreamPlayer = _s._rueda_campanas[(_s._sig_campana - 1 + _s._rueda_campanas.size()) % _s._rueda_campanas.size()]
	var db_tintin: float = float(SonidoNoche.AJUSTES_NOCHE["esquila_armada"]["db"])
	_comprobar("la llamada suena llamada_db (-6) más floja que el tintín de armarse, y sin cambiar de tono",
		is_equal_approx(vl.volume_db, db_tintin - 6.0) and vl.pitch_scale == 1.0, "%s · %s" % [vl.volume_db, vl.pitch_scale])
	_comprobar("y repite cada 8 s: 3 en 24 s", _mirar(240, true, false, false) == 3)
	_s.llamada_db = -2.0
	_mirar(80, true, false, false)
	vl = _s._rueda_campanas[(_s._sig_campana - 1 + _s._rueda_campanas.size()) % _s._rueda_campanas.size()]
	_comprobar("llamada_db en el otro sentido (-2)", is_equal_approx(vl.volume_db, db_tintin - 2.0), str(vl.volume_db))
	_s.llamada_db = -6.0
	_s.mirar_campana(false, false, false, 0.1)
	_comprobar("sin campana lista no llama nunca", _mirar(200, false, false, false) == 0)
	_mirar(50, true, false, false)
	_mirar(1, true, true, false)
	_comprobar("en el saque calla, y al salir cuenta desde cero (5 s antes no cuentan)",
		_mirar(300, true, true, false) == 0 and _mirar(79, true, false, false) == 0 and _mirar(1, true, false, false) == 1)
	_comprobar("con llamada_arriba = true, arriba también llama", _mirar(80, true, false, true) == 1)
	_s.llamada_arriba = false
	_comprobar("con llamada_arriba = false, arriba calla", _mirar(300, true, false, true) == 0)
	_comprobar("y abajo sigue llamando", _mirar(80, true, false, false) == 1)
	_s.llamada_arriba = true
	_s.llamada_cada_s = 3.0
	_comprobar("llamada_cada_s en el otro sentido (3 s): una a los 3 s", _mirar(29, true, false, false) == 0 and _mirar(1, true, false, false) == 1)
	_s.llamada_cada_s = 0.0
	_comprobar("con llamada_cada_s = 0 no repite", _mirar(1000, true, false, false) == 0)
	_s.llamada_cada_s = 8.0
	_mirar(1, false, false, false)
	_s.pausar(true)
	_comprobar("en pausa no llama", _mirar(200, true, false, false) == 0)
	_s.pausar(false)
	_s.mudo = true
	_comprobar("con mudo no llama", _mirar(200, true, false, false) == 0)
	_s.mudo = false
	_s.callar_todo()

	# --- el latido de la vela baja en el saque
	_s.latido_en_saque = true
	_comprobar("con latido_en_saque = true el latido nunca calla", not _s.latido_calla(true) and not _s.latido_calla(false))
	_s.latido_en_saque = false
	_comprobar("con latido_en_saque = false calla en el saque, y fuera no", _s.latido_calla(true) and not _s.latido_calla(false))
	_s.latido_en_saque = true

	# --- el agache
	await _esperar(0.1)
	_s.reproducir("bumper")
	var vb := _voz_mesa()
	_s.campanada(10.0)
	_comprobar("al arrancar una campanada, el golpe de la mesa que sonaba baja agache_db (-8)",
		_s.agache_ahora() == -8.0 and is_equal_approx(vb.volume_db, _db_mesa("bumper") - 8.0), "%s · %s" % [_s.agache_ahora(), vb.volume_db])
	_s.reproducir("banco")
	var vn := _voz_mesa()
	_comprobar("y uno que empieza mientras, también", is_equal_approx(vn.volume_db, _db_mesa("banco") - 8.0), str(vn.volume_db))
	_s.reproducir("carga")
	_comprobar("lo de cripta no se agacha", is_equal_approx(_voz_cripta("carga").volume_db, -8.7), str(_voz_cripta("carga").volume_db))
	await _esperar(0.6)
	var medio: float = _s.agache_ahora()
	_comprobar("a los 0,6 s va de vuelta (entre -8 y 0)", medio > -8.0 and medio < 0.0 and is_equal_approx(vb.volume_db, _db_mesa("bumper") + medio),
		"%s · %s" % [medio, vb.volume_db])
	await _esperar(0.4)
	_comprobar("a los 1,0 s, de vuelta a su volumen", _s.agache_ahora() == 0.0 and is_equal_approx(vb.volume_db, _db_mesa("bumper")),
		"%s · %s" % [_s.agache_ahora(), vb.volume_db])
	_s.dar_hora(1, 0.3)
	await _esperar(0.35)
	_comprobar("las campanadas de la hora también agachan", _s.agache_ahora() == -8.0, str(_s.agache_ahora()))
	_s.callar_todo()
	_comprobar("callar_todo acaba el agache", _s.agache_ahora() == 0.0)
	_s.agache_db = -3.0
	_s.reproducir("bumper")
	vb = _voz_mesa()
	_s.campanada(10.0)
	_comprobar("agache_db en el otro sentido (-3)", is_equal_approx(vb.volume_db, _db_mesa("bumper") - 3.0), str(vb.volume_db))
	_s.callar_todo()
	_s.agache_db = 0.0
	_s.reproducir("bumper")
	vb = _voz_mesa()
	_s.campanada(10.0)
	_comprobar("con agache_db = 0 no baja nada", is_equal_approx(vb.volume_db, _db_mesa("bumper")), str(vb.volume_db))
	_s.agache_db = -8.0
	_s.callar_todo()

	# --- mudo y pausa con cripta
	_vacio()
	_s.mudo = true
	for nombre in SonidoNoche.CRIPTA:
		_s.reproducir(nombre)
	_s.chorro(10.0)
	_s.repique(2000.0)
	_s.derrame(5000.0)
	await _esperar(0.8)
	_comprobar("con cripta y mudo nada suena", _s.oidos.size() == 0, _oido())
	_s.mudo = false

	# --- y al volver a false, el 7-dic tal cual
	_s.cripta = false
	await _como_el_7dic("cripta vuelta a false")
