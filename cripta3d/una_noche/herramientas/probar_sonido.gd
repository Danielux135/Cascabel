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
##
##     python cripta3d/herramientas/godot3d.py guion res://cripta3d/una_noche/herramientas/probar_sonido.gd --tiempo 300 --lineas 0
##
## Imprime una línea por fallo y, al final, «probar_sonido: N comprobaciones, F fallos».

const SonidoNoche := preload("res://cripta3d/una_noche/sonido_noche.gd")

## Duración prevista de cada wav, en segundos: [mínimo, máximo] (alba: «4–5 s»).
const DURACIONES := {
	"campanada_chica": [1.5, 1.5], "campanada_mediana": [2.5, 2.5],
	"campanada_grande": [4.0, 4.0], "hora": [1.2, 1.2], "alba": [4.0, 5.0],
	"esquila_carga": [0.25, 0.25], "esquila_armada": [0.8, 0.8], "cera_cae": [0.4, 0.4],
	"vela_enciende": [0.6, 0.6], "vela_baja": [0.5, 0.5], "vela_apagada": [1.2, 1.2],
}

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
