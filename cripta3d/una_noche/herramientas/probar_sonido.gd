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
##   * la rueda de lo que enseña: una voz libre si la hay y, con las cuatro sonando, la
##     que menos le queda (no el chorro); si empatan, la que toca en orden;
##   * cada interruptor de `[sonido]` en los dos sentidos;
##   * y al volver a `cripta` en false, lo del 7-dic tal cual.
## Y LA MESA DE CRIPTA (paso 4; `_mesa()`):
##   * los veintiséis wav de la mesa cargan, duran lo previsto y van a su nivel (escrito a
##     mano); los dos bucles quedan importados como bucle y los demás no;
##   * con `mesa_cripta` en false (con y sin `cripta`), los golpes de la mesa del 7-dic y
##     nada nuevo; con `cripta` en false, aunque `mesa_cripta` esté en true, igual;
##   * con los dos: los del 2D callados, la pala, la caída y el banco convertidos, cada
##     golpe con su nombre y su volumen, el tono que varía y el que no;
##   * el tope de ráfagas (70 ms por pieza y `tope_rafaga` por décima), que los raíles, la
##     campana y la pala no cuentan ni se saltan, y el tope en los dos sentidos;
##   * el agache también en los golpes nuevos, y no en los bucles;
##   * los bucles: se preguntan cada fotograma, callan en mudo, en pausa y con
##     `callar_todo`, y la llama solo con la vela;
##   * `braseros_afinados`, `mesa_db`, `pala_db` y `sala_db` en los dos sentidos.
## Y LO QUE PIDE LA ESCENA (17-dic; `_escena()`): los cinco huecos de la revisión D6 del
## 11-dic. Se crea `una_noche.gd` SIN meterla en el árbol (sin mundo, sin pantalla, sin
## grabar nada) con una mesa grande de verdad, y se le hacen las preguntas de la escena:
##   * cada señal de la mesa suena con la pieza que toca (brasero abajo, incensario
##     arriba, con y sin notas; goma, poste, banco, torno, sarcófago, relicario, raíles);
##   * con una hora, el toque no da campanada suelta ni chorro; el alba corta la cola;
##     la vela apagada se lleva el chorro que esperaba;
##   * lo que la escena le pasa cada fotograma a `mirar_sala` y a `mirar_campana` (se
##     lee del código de `_process` y se evalúa con la noche puesta a mano): la llama
##     con la vela encendida y no en el fin, «arriba» con la bola en el ÁBSIDE, el
##     delta tal cual y una sola llamada por fotograma.
## Y LAS CINCO OPCIONES DEL SONIDO (17-dic; `_opciones()`), de serie en false: que nacen en
## false; `agache_hora` (la hora y el alba agachan la mesa, con sus tiempos, y los bordes:
## sin cripta, con agache_db = 0, la vela no); el aire que se funde (`mirar_sala` en false:
## en un segundo, vuelve entero, a medio fundir, mudo, `callar_todo`, pausa); y con la
## escena suelta, `dianas_sueltas` (dos dianas del banco suenan una o dos veces, la misma
## diana una, la décima sigue), `campanada_por_valor` (seis toques, con hora, sin cripta),
## `agache_hora` con las señales de la noche y `aire_calla_al_final` (lo que `_process` le
## pasa a `mirar_sala`, en cada estado). `primera_bola_suena` la mira la sonda de la escena.
## Nada de eso espera al reloj: el tiempo del sonido se pasa a mano.
## Y LOS SONIDOS DE LAS MEJORAS (22-dic; `_mejoras()`), de serie en false: apagados no suena ni
## espera nada y no hay un reproductor de más; encendidos, los trece wav (duración, pico, que no
## están vacíos ni rotos), cada método pide el suyo y nada más, a su volumen; la oferta y la
## cera esperan a la campanada y a la hora; la gota, por lo que entró; los braseros suben de tono
## hasta el décimo; `mejoras_db` y su techo; mudo, pausa, `callar_todo` y vela apagada.
##
##     python cripta3d/herramientas/godot3d.py guion res://cripta3d/una_noche/herramientas/probar_sonido.gd --tiempo 300 --lineas 0
##
## PARA VER QUE FALLA cuando debe: `-- --sustituir=res://cripta3d/una_noche/una_noche.gd=C:/copia_rota.gd`
## (como en `sonda_disco.gd`) hace que lo de la escena se lea y se cargue de la copia.
## Solo vale para `una_noche.gd` (el sonido va precargado). Las copias rotas, FUERA del repo.
## Si no entiende lo que se le da (otro formato, otro guion que no es `una_noche.gd`, una
## copia que no existe), para en rojo con «no sé qué sustituir» y no comprueba nada más.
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
	var mal := _sustituir_mal()
	if mal != "":
		_comprobar("no sé qué sustituir: «%s» (aquí va --sustituir=%s=RUTA de una copia que exista)" % [mal, RUTA_ESCENA_GD], false)
		print("probar_sonido: %d comprobaciones, %d fallos" % [_n, _fallos])
		quit(1)
		return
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
	await _mesa()
	_escena()
	_opciones()
	await _mejoras()

## Lo oído desde el último `_vacio()`, como texto, para comparar.
func _oido() -> String:
	return ",".join(_s.oidos)

## El reproductor que acaba de usar `_sonar_cripta` (el último de su rueda).
func _voz_cripta(nombre: String) -> AudioStreamPlayer:
	if nombre in GRANOS:
		return _s._rueda_repique[(_s._sig_repique - 1 + _s._rueda_repique.size()) % _s._rueda_repique.size()]
	return _s._rueda_ensena[(_s._sig_ensena - 1 + _s._rueda_ensena.size()) % _s._rueda_ensena.size()]

## Cuántas voces de la rueda de lo que enseña están sonando.
func _suenan_ensena() -> int:
	var n := 0
	for v: AudioStreamPlayer in _s._rueda_ensena:
		if v.playing:
			n += 1
	return n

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
		if not (f in SonidoNoche.NUEVOS or f in SonidoNoche.CRIPTA or f in SonidoNoche.MESA_CRIPTA
				or f in SonidoNoche.SONIDOS_MEJORAS):
			sobran.append(f)
	var faltan := PackedStringArray()
	for f in SonidoNoche.NUEVOS + SonidoNoche.CRIPTA + SonidoNoche.MESA_CRIPTA + SonidoNoche.SONIDOS_MEJORAS:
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
	# La vela se apaga antes del medio segundo: la escena llama a callar_campanadas y
	# callar_chorro. El chorro no suena; callar_campanadas solo (la hora) no se lo lleva.
	_vacio()
	_s.chorro(10.0)
	await _esperar(0.2)
	_s.callar_campanadas()
	var sigue: String = _s.chorro_pendiente()
	_s.callar_chorro()
	await _esperar(0.8)
	_comprobar("callar_chorro se lleva el chorro que esperaba (y callar_campanadas no)",
		sigue == "chorro_mediano" and _s.oidos.size() == 0 and _s.chorro_pendiente() == "", "%s · %s" % [sigue, _oido()])
	# (El tiempo, a mano: con el reloj de verdad y el equipo cargado, un fotograma largo la hacía
	# fallar de vez en cuando. Lo mismo la del hueco de los granos.)
	_vacio()
	_s.chorro(10.0)
	_pasar(0.2)
	_s.pausar(true)
	_pasar(1.0)
	var en_pausa: int = _s.oidos.size()
	_s.pausar(false)
	var tras: Array = _pasar(0.6)
	_comprobar("en pausa el chorro espera, y al seguir suena con lo que le faltaba (unos 0,3 s)",
		en_pausa == 0 and tras.size() == 1 and absf(float(tras[0][0]) - 0.3) < 0.08, "%d · %s" % [en_pausa, str(tras)])
	_s.callar_todo()
	# La rueda de lo que enseña (4 voces) busca primero una voz libre: un chorro largo no
	# lo corta lo que llega después mientras quede otra voz callada. Chorro y tres cargas
	# llenan la rueda; una carga acaba (se para a mano) y la quinta va a esa, no al chorro.
	_vacio()
	_s.reproducir("chorro_grande")
	var voz_chorro := _voz_cripta("chorro_grande")
	for _k in 3:
		_s.reproducir("carga")
	var acabada := _voz_cripta("carga")
	acabada.stop()
	_s.reproducir("carga")
	var chorro_sigue: bool = voz_chorro.playing and voz_chorro.stream == _s._cripta.get("chorro_grande")
	_comprobar("la rueda de lo que enseña busca una voz libre: la quinta no corta el chorro",
		chorro_sigue and _voz_cripta("carga") == acabada and acabada.playing,
		"chorro sigue %s · %s" % [str(chorro_sigue), _oido()])
	_s.callar_todo()
	# El caso del hallazgo (revisión D3, punto 3), sin parar nada a mano: el chorro grande
	# a su medio segundo, dos cargas, el pozo y, en el mismo instante, el derrame. Las
	# cuatro voces suenan cuando llega el derrame, y el chorro tiene que seguir en la suya.
	# (Los huecos van más juntos que en el hallazgo, para que ninguna carga acabe antes.)
	_vacio()
	_s.chorro(25.0)
	await _esperar(0.6)
	var voz_grande := _voz_cripta("chorro_grande")
	_s.reproducir("carga")
	await _esperar(0.5)
	_s.reproducir("carga")
	await _esperar(0.5)
	_s.reproducir("pozo")
	var llenas := _suenan_ensena()
	_s.derrame(300.0)
	var grande_sigue: bool = voz_grande.playing and voz_grande.stream == _s._cripta.get("chorro_grande")
	_comprobar("con las cuatro voces sonando (chorro grande, dos cargas y el pozo), el derrame no corta el chorro",
		llenas == 4 and _oido() == "chorro_grande,carga,carga,pozo,derrame_chico" and grande_sigue
			and _voz_cripta("derrame_chico") != voz_grande,
		"sonaban %d · chorro sigue %s · %s" % [llenas, str(grande_sigue), _oido()])
	_s.callar_todo()
	# Con las cuatro sonando, la quinta pisa la voz a la que MENOS le queda (lo que dura
	# menos lo que lleva). El chorro grande y una carga empiezan juntos; 0,8 s después, la
	# soga y el pozo. Al chorro le quedan unos 2 s, a la carga 0,75, a la soga 0,9 y al
	# pozo 2,05: el derrame va a la voz de la carga. Con la regla vieja («la que toca»)
	# pisaría el chorro; mirando solo lo que dura cada uno, la soga.
	_vacio()
	_s.reproducir("chorro_grande")
	var voz_g := _voz_cripta("chorro_grande")
	_s.reproducir("carga")
	var voz_c := _voz_cripta("carga")
	await _esperar(0.8)
	_s.reproducir("soga_tensa")
	var voz_s := _voz_cripta("soga_tensa")
	_s.reproducir("pozo")
	var cuatro := _suenan_ensena()
	_s.reproducir("derrame_chico")
	var voz_d := _voz_cripta("derrame_chico")
	_comprobar("con las cuatro voces sonando, la quinta pisa la que menos le queda (la carga), no el chorro ni la soga",
		cuatro == 4 and voz_d == voz_c and voz_g.playing and voz_g.stream == _s._cripta.get("chorro_grande")
			and voz_s.playing and voz_s.stream == _s._cripta.get("soga_tensa"),
		"sonaban %d · pisa %s · %s" % [cuatro,
			"la carga" if voz_d == voz_c else ("el chorro" if voz_d == voz_g else ("la soga" if voz_d == voz_s else "otra")), _oido()])
	_s.callar_todo()
	# Cuatro iguales empezadas a la vez: empatan, y la quinta pisa la que toca en orden
	# (la primera de las cuatro).
	var toca: int = _s._sig_ensena
	for _k in 4:
		_s.reproducir("carga")
	var iguales := _suenan_ensena()
	_s.reproducir("carga")
	_comprobar("con cuatro iguales empezadas a la vez, la quinta pisa la que toca en orden",
		iguales == 4 and _voz_cripta("carga") == _s._rueda_ensena[toca]
			and _s._sig_ensena == (toca + 1) % _s._rueda_ensena.size(),
		"sonaban %d · tocaba %d · siguiente %d" % [iguales, toca, _s._sig_ensena])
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
	_pasar(0.2)
	_s.repique(9000.0)
	_comprobar("a los 0,2 s todavía nada", _oido() == "repique_2", _oido())
	_pasar(0.1)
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

# ======================================================================== LA MESA (paso 4)

## Lo que duran los de la mesa (s), medido en lo que saca `sonidos_cripta.py`.
const DURACIONES_MESA := {
	"rail_entrar": 1.321, "saque": 1.800, "sumidero": 1.650, "brasero_sin_nota": 0.444,
	"incensario_sin_nota": 0.376, "brasero_afinado_re4": 1.650, "brasero_afinado_la4": 1.650,
	"brasero_afinado_fa4": 1.650, "incensario_afinado_sol5": 1.600, "incensario_afinado_re6": 1.600,
	"incensario_afinado_do6": 1.600, "lapida": 1.400, "escudo": 1.550, "exvoto": 1.450,
	"banco_completo": 1.840, "sarcofago": 2.310, "relicario": 1.800, "goma": 0.447, "poste": 0.313,
	"torno": 0.520, "lanzador": 1.320, "bola_nueva": 1.600, "caida_rail": 1.281, "pala_pulsar": 0.070,
	"aire_sala_bucle": 16.0, "llama_bucle": 10.0,
}
## Su nivel en el juego (dB), A MANO: el «pico del borrador» de la tabla de
## `sonidos_cripta.py --tabla` más 3; en los bucles, lo que baja el fichero (22,9 y 22,6).
const NIVELES_MESA := {
	"rail_entrar": -11.0, "saque": -11.0, "sumidero": -10.2, "brasero_sin_nota": -8.0,
	"incensario_sin_nota": -12.0, "brasero_afinado_re4": -7.5, "brasero_afinado_la4": -7.5,
	"brasero_afinado_fa4": -7.5, "incensario_afinado_sol5": -10.2, "incensario_afinado_re6": -10.2,
	"incensario_afinado_do6": -10.2, "lapida": -6.9, "escudo": -8.7, "exvoto": -11.9,
	"banco_completo": -5.0, "sarcofago": -3.0, "relicario": -9.4, "goma": -12.0, "poste": -20.0,
	"torno": -13.0, "lanzador": -10.2, "bola_nueva": -16.0, "caida_rail": -7.0, "pala_pulsar": -20.1,
	"aire_sala_bucle": -22.9, "llama_bucle": -22.6,
}
## Y la cifra de tono de cada uno, también a mano (D2 donde la hay; si no, la del sonido de hoy
## que sustituye; 0 en afinados, banco, sarcófago, relicario, lanzador y bola nueva).
const TONOS_MESA := {
	"rail_entrar": 0.07, "saque": 0.02, "sumidero": 0.02, "brasero_sin_nota": 0.07,
	"incensario_sin_nota": 0.07, "brasero_afinado_re4": 0.0, "brasero_afinado_la4": 0.0,
	"brasero_afinado_fa4": 0.0, "incensario_afinado_sol5": 0.0, "incensario_afinado_re6": 0.0,
	"incensario_afinado_do6": 0.0, "lapida": 0.08, "escudo": 0.08, "exvoto": 0.08,
	"banco_completo": 0.0, "sarcofago": 0.0, "relicario": 0.0, "goma": 0.07, "poste": 0.07,
	"torno": 0.07, "lanzador": 0.0, "bola_nueva": 0.0, "caida_rail": 0.05, "pala_pulsar": 0.06,
}
## Los golpes de la mesa (cuentan en el tope) y los raíles (no cuentan).
const GOLPES := ["brasero_sin_nota", "incensario_sin_nota", "brasero_afinado_re4",
	"brasero_afinado_la4", "brasero_afinado_fa4", "incensario_afinado_sol5", "incensario_afinado_re6",
	"incensario_afinado_do6", "lapida", "escudo", "exvoto", "banco_completo", "sarcofago", "relicario",
	"goma", "poste", "torno", "lanzador", "bola_nueva", "caida_rail"]
const RAILES := ["rail_entrar", "saque", "sumidero"]
## Lo que el 2D pide y, con la mesa de cripta, se calla o se convierte.
const DEL_2D := ["bumper", "target", "banco", "rampa_entrada", "rampa_fallada", "platillo",
	"caida", "rampa_salida", "flipper"]

## El reproductor de la mesa nueva que acaba de sonar.
func _voz_mesa_nueva() -> AudioStreamPlayer:
	return _s._rueda_mesa[(_s._sig_mesa - 1 + _s._rueda_mesa.size()) % _s._rueda_mesa.size()]

## Deja pasar el tope (avanza el reloj del sonido medio segundo) y vacía lo oído.
func _limpiar_tope() -> void:
	_s._process(0.5)
	_vacio()

## Los golpes del 2D, con `mesa_cripta` en false: suenan con su nombre (y «drenaje», con
## `cripta`, es el pozo); nada de lo nuevo suena, ni pedido ni por golpe_mesa, ni los bucles.
func _mesa_como_el_7dic(cuando: String) -> void:
	_limpiar_tope()
	for nombre in DEL_2D:
		_s.reproducir(nombre)
	_comprobar("%s: los golpes del 2D suenan con su nombre" % cuando, _oido() == ",".join(PackedStringArray(DEL_2D)), _oido())
	_limpiar_tope()
	for nombre in SonidoNoche.MESA_CRIPTA:
		_s.reproducir(nombre)
		_s.golpe_mesa(nombre, nombre)
	_s.mirar_sala(true, true)
	_comprobar("%s: nada de la mesa nueva suena, ni los bucles" % cuando,
		_s.oidos.size() == 0 and not _s.bucle_suena("aire_sala_bucle") and not _s.bucle_suena("llama_bucle"), _oido())
	_s.callar_todo()

func _mesa() -> void:
	# --- los veintiséis cargan, duran lo previsto, van a su nivel; los bucles, bucle
	_comprobar("hay veintiséis sonidos de la mesa", SonidoNoche.MESA_CRIPTA.size() == 26, str(SonidoNoche.MESA_CRIPTA.size()))
	var niveles_mal := PackedStringArray()
	for nombre in SonidoNoche.MESA_CRIPTA:
		var st: AudioStream = _s._mesa.get(nombre)
		_comprobar("carga %s" % nombre, st != null)
		if st == null:
			continue
		var previsto: float = DURACIONES_MESA[nombre]
		_comprobar("dura lo previsto %s" % nombre, absf(st.get_length() - previsto) <= previsto * 0.1,
			"%.3f s, previsto %.3f" % [st.get_length(), previsto])
		if not is_equal_approx(float((SonidoNoche.AJUSTES_MESA[nombre] as Dictionary)["db"]), float(NIVELES_MESA[nombre])):
			niveles_mal.append(nombre)
		var wav := st as AudioStreamWAV
		var bucle := nombre.ends_with("_bucle")
		_comprobar("%s %s" % [nombre, "queda importado como bucle hacia delante" if bucle else "no es bucle"],
			wav != null and (wav.loop_mode == AudioStreamWAV.LOOP_FORWARD) == bucle,
			"modo %s" % (wav.loop_mode if wav != null else -1))
	_comprobar("cada golpe de la mesa a su nivel del borrador (escrito a mano)", niveles_mal.is_empty(), str(niveles_mal))
	_comprobar("de serie, mesa_cripta = false, braseros sin nota, tope 3",
		not _s.mesa_cripta and not _s.braseros_afinados and _s.tope_rafaga == 3)

	# --- sin la mesa de cripta: el 7-dic (con cripta y sin ella), y con cripta en false
	# aunque mesa_cripta esté en true, igual.
	_s.cripta = true
	await _mesa_como_el_7dic("cripta y mesa_cripta = false")
	_s.cripta = false
	_s.mesa_cripta = true
	await _mesa_como_el_7dic("cripta = false y mesa_cripta = true")
	await _como_el_7dic("cripta = false y mesa_cripta = true")

	# --- con las dos: los del 2D callados o convertidos
	_s.cripta = true
	_limpiar_tope()
	for nombre in DEL_2D:
		_s.reproducir(nombre)
		_s._process(0.2)
	_comprobar("con la mesa de cripta, de los golpes del 2D solo suenan banco, caída y pala, convertidos",
		_oido() == "banco_completo,caida_rail,pala_pulsar", _oido())
	_limpiar_tope()
	_s.reproducir("drenaje")
	_s.reproducir("atrasar")
	_s.reproducir("carga")
	_comprobar("y lo de la campana sigue igual (pozo, tintín, carga)", _oido() == "pozo,esquila_armada,carga", _oido())

	# --- cada golpe con su nombre, nada más, y su volumen
	var mal := PackedStringArray()
	for nombre in GOLPES + RAILES + ["pala_pulsar"]:
		_limpiar_tope()
		_s.golpe_mesa(nombre, "una")
		var v := _voz_mesa_nueva()
		if _oido() != nombre or v.stream != _s._mesa[nombre] or not is_equal_approx(v.volume_db, float(NIVELES_MESA[nombre])):
			mal.append("%s → «%s» a %s dB" % [nombre, _oido(), v.volume_db])
	_comprobar("cada golpe de la mesa suena con su nombre, una vez y a su nivel", mal.is_empty(), str(mal))
	_limpiar_tope()
	for nombre in ["aire_sala_bucle", "llama_bucle", "no_existe", "bumper"]:
		_s.golpe_mesa(nombre, "x")
	_comprobar("golpe_mesa no suena los bucles ni lo que no es de la mesa", _s.oidos.size() == 0, _oido())

	# --- el tono: lo que lleva cifra varía dentro de ella; lo que no, clavado
	var tono_mal := PackedStringArray()
	for nombre in GOLPES + RAILES + ["pala_pulsar"]:
		var tono := float(TONOS_MESA[nombre])
		var distintos := {}
		for k in 12:
			_s._process(0.2)
			_s.golpe_mesa(nombre, "t")
			var p := _voz_mesa_nueva().pitch_scale
			distintos[snappedf(p, 0.0001)] = true
			if p < 1.0 - tono - 1.0e-6 or p > 1.0 + tono + 1.0e-6:
				tono_mal.append("%s fuera: %s" % [nombre, p])
		if tono <= 0.0 and distintos.size() != 1:
			tono_mal.append("%s varía y no debe" % nombre)
		if tono > 0.0 and distintos.size() < 3:
			tono_mal.append("%s no varía (±%s)" % [nombre, tono])
	_comprobar("el tono: los que llevan cifra varían dentro de ella; afinados, banco, sarcófago, relicario, lanzador y bola nueva, clavados",
		tono_mal.is_empty(), str(tono_mal))

	# --- EL TOPE: 70 ms por pieza
	_limpiar_tope()
	var s0: int = _s.saltados
	_s.golpe_mesa("poste", "poste@1")
	_s.golpe_mesa("poste", "poste@1")
	_s._process(0.05)
	_s.golpe_mesa("poste", "poste@1")
	_comprobar("la misma pieza no repite antes de 70 ms (dos saltadas)", _oido() == "poste" and _s.saltados - s0 == 2,
		"%s · saltados %d" % [_oido(), _s.saltados - s0])
	_s._process(0.03)
	_s.golpe_mesa("poste", "poste@1")
	_comprobar("a los 80 ms, sí", _oido() == "poste,poste", _oido())
	_limpiar_tope()
	_s.golpe_mesa("poste", "poste@1")
	_s.golpe_mesa("poste", "poste@2")
	_comprobar("dos piezas distintas con el mismo sonido, a la vez, suenan las dos", _oido() == "poste,poste", _oido())
	# --- EL TOPE: como mucho `tope_rafaga` golpes de mesa nuevos por décima
	_limpiar_tope()
	s0 = _s.saltados
	for k in 5:
		_s.golpe_mesa("brasero_sin_nota", "b%d" % k)
	_comprobar("con tope 3, de cinco braseros a la vez suenan 3 y se saltan 2", _s.oidos.size() == 3 and _s.saltados - s0 == 2,
		"%s · saltados %d" % [_oido(), _s.saltados - s0])
	_comprobar("los saltados se cuentan por nombre", int(_s.saltados_por.get("brasero_sin_nota", 0)) >= 2, str(_s.saltados_por))
	_s._process(0.06)
	_s.golpe_mesa("goma", "g")
	_comprobar("dentro de la misma décima, otro golpe tampoco", _s.oidos.size() == 3, _oido())
	_s._process(0.05)
	_s.golpe_mesa("goma", "g")
	_comprobar("pasada la décima del primero, vuelve a caber", _s.oidos.size() == 4, _oido())
	_limpiar_tope()
	for k in 3:
		_s.golpe_mesa("lapida", "l%d" % k)
	for nombre in RAILES:
		_s.golpe_mesa(nombre, nombre)
		_s.golpe_mesa(nombre, nombre)
	_s.reproducir("flipper")
	_s.reproducir("carga")
	_s.reproducir("atrasar")
	_s.reproducir("drenaje")
	_s.reproducir("campanada_chica")
	_s.reproducir("cera_cae")
	_comprobar("con la décima llena, los raíles (aunque repitan), la pala, la campana y la vela suenan todos",
		_oido() == "lapida,lapida,lapida,rail_entrar,rail_entrar,saque,saque,sumidero,sumidero,pala_pulsar,carga,esquila_armada,pozo,campanada_chica,cera_cae",
		_oido())
	_s.golpe_mesa("escudo", "e")
	_comprobar("y no cuentan: sigue llena para los golpes", _s.oidos.size() == 15, _oido())
	_s.callar_todo()
	_limpiar_tope()
	_s.reproducir("flipper")
	_s.reproducir("flipper")
	_comprobar("la pala sí guarda sus 70 ms", _oido() == "pala_pulsar", _oido())
	for tope in [0, 5, 1]:
		_s.tope_rafaga = tope
		_limpiar_tope()
		for k in 7:
			_s.golpe_mesa("torno", "t%d" % k)
		var quiere: int = 7 if tope == 0 else tope
		_comprobar("con tope_rafaga = %d suenan %d de 7 a la vez" % [tope, quiere], _s.oidos.size() == quiere, _oido())
	_s.tope_rafaga = 3
	_s.callar_todo()

	# --- el agache, también en los golpes nuevos
	_limpiar_tope()
	_s.golpe_mesa("sarcofago", "s")
	var va := _voz_mesa_nueva()
	_s.mirar_sala(true, true)
	_s.campanada(10.0)
	_comprobar("al arrancar una campanada, el golpe nuevo que sonaba baja agache_db",
		is_equal_approx(va.volume_db, -3.0 - 8.0), str(va.volume_db))
	_s.golpe_mesa("lapida", "l")
	_comprobar("y uno nuevo que empieza mientras, también", is_equal_approx(_voz_mesa_nueva().volume_db, -6.9 - 8.0),
		str(_voz_mesa_nueva().volume_db))
	_comprobar("los bucles no se agachan", is_equal_approx(_s._v_aire.volume_db, -22.9) and is_equal_approx(_s._v_llama.volume_db, -22.6),
		"%s · %s" % [_s._v_aire.volume_db, _s._v_llama.volume_db])
	_s._process(1.0)
	_comprobar("al acabar el agache, el golpe nuevo vuelve a su volumen", is_equal_approx(va.volume_db, -3.0), str(va.volume_db))
	_s.callar_todo()

	# --- los bucles, preguntados cada fotograma
	_vacio()
	_s.mirar_sala(true, false)
	_comprobar("el aire suena y la llama no (vela apagada)", _s.bucle_suena("aire_sala_bucle") and not _s.bucle_suena("llama_bucle"))
	for k in 30:
		_s.mirar_sala(true, true)
	_comprobar("preguntar cada fotograma no los vuelve a arrancar (aire y llama, una vez cada uno)",
		_oido() == "aire_sala_bucle,llama_bucle" and _s.bucle_suena("llama_bucle"), _oido())
	_s.mirar_sala(true, false)
	_comprobar("al apagarse la vela, la llama calla", not _s.bucle_suena("llama_bucle") and _s.bucle_suena("aire_sala_bucle"))
	_s.mirar_sala(true, true)
	_s.pausar(true)
	_comprobar("en pausa los dos se paran donde van", not _s.bucle_suena("aire_sala_bucle") and _s._v_aire.stream_paused and _s._v_llama.stream_paused)
	_s.mirar_sala(true, true)
	_comprobar("y preguntarles en pausa no los arranca", not _s.bucle_suena("aire_sala_bucle") and not _s.bucle_suena("llama_bucle"))
	_s.pausar(false)
	_comprobar("al quitar la pausa siguen", _s.bucle_suena("aire_sala_bucle") and _s.bucle_suena("llama_bucle"))
	_s.callar_todo()
	_comprobar("callar_todo los calla", not _s.bucle_suena("aire_sala_bucle") and not _s.bucle_suena("llama_bucle"))
	_s.mudo = true
	_s.mirar_sala(true, true)
	_comprobar("con mudo (la portada) no suenan", not _s.bucle_suena("aire_sala_bucle") and not _s.bucle_suena("llama_bucle"))
	_s.mudo = false
	_s.mirar_sala(true, true)
	_s.mesa_cripta = false
	_s.mirar_sala(true, true)
	_comprobar("con mesa_cripta en false, los que sonaban callan al fotograma siguiente",
		not _s.bucle_suena("aire_sala_bucle") and not _s.bucle_suena("llama_bucle"))
	_s.mesa_cripta = true
	_s.mirar_sala(true, true)
	_s.cripta = false
	_s.mirar_sala(true, true)
	_comprobar("con cripta en false, también", not _s.bucle_suena("aire_sala_bucle") and not _s.bucle_suena("llama_bucle"))
	_s.cripta = true
	_s.callar_todo()

	# --- los interruptores en los dos sentidos
	_comprobar("sin afinar: braseros e incensarios sin nota",
		_s.nombre_brasero(0) == "brasero_sin_nota" and _s.nombre_brasero(2) == "brasero_sin_nota"
		and _s.nombre_incensario(1) == "incensario_sin_nota")
	_s.braseros_afinados = true
	_comprobar("con braseros_afinados: cada uno su nota (re4, la4, fa4 · sol5, re6, do6), y fuera de 0-2 sin nota",
		_s.nombre_brasero(0) == "brasero_afinado_re4" and _s.nombre_brasero(1) == "brasero_afinado_la4"
		and _s.nombre_brasero(2) == "brasero_afinado_fa4" and _s.nombre_incensario(0) == "incensario_afinado_sol5"
		and _s.nombre_incensario(1) == "incensario_afinado_re6" and _s.nombre_incensario(2) == "incensario_afinado_do6"
		and _s.nombre_brasero(3) == "brasero_sin_nota")
	_s.braseros_afinados = false
	for d in [2.5, -4.0]:
		_s.mesa_db = d
		_s.pala_db = -d
		_s.sala_db = d * 2.0
		var vm := PackedStringArray()
		for nombre in ["lapida", "rail_entrar", "pala_pulsar"]:
			_limpiar_tope()
			_s.golpe_mesa(nombre, nombre)
			var quiere: float = float(NIVELES_MESA[nombre]) + (-float(d) if nombre == "pala_pulsar" else float(d))
			if not is_equal_approx(_voz_mesa_nueva().volume_db, quiere):
				vm.append("%s %s (quiere %s)" % [nombre, _voz_mesa_nueva().volume_db, quiere])
		_s.mirar_sala(true, true)
		if not is_equal_approx(_s._v_aire.volume_db, -22.9 + d * 2.0) or not is_equal_approx(_s._v_llama.volume_db, -22.6 + d * 2.0):
			vm.append("sala %s %s" % [_s._v_aire.volume_db, _s._v_llama.volume_db])
		_comprobar("mesa_db %s sube golpes y raíles, pala_db %s la pala y sala_db %s los bucles, cada uno lo suyo" % [d, -d, d * 2.0],
			vm.is_empty(), str(vm))
		_s.callar_todo()
	_s.mesa_db = 0.0
	_s.pala_db = 0.0
	_s.sala_db = 0.0

	# --- mudo y pausa
	_limpiar_tope()
	_s.mudo = true
	for nombre in GOLPES:
		_s.golpe_mesa(nombre, nombre)
	_s.reproducir("flipper")
	_s.mudo = false
	_s.pausar(true)
	_s.golpe_mesa("lapida", "x")
	_s.pausar(false)
	_comprobar("con mudo o en pausa no suena ningún golpe", _s.oidos.size() == 0, _oido())

	# --- y al volver a false, el 7-dic
	_s.mesa_cripta = false
	await _mesa_como_el_7dic("mesa_cripta vuelta a false")
	_s.cripta = false
	await _como_el_7dic("todo vuelto a false")

	# --- los nombres que pide la escena existen (repaso a la contra, 11-dic): `golpe_mesa`
	# calla sin avisar un nombre que no conoce, así que una errata en `una_noche.gd`
	# («tornoo») dejaría muda una pieza sin que nada falle. Se leen del código de la escena
	# los nombres escritos tal cual en `_golpe_mesa("…"` y en `PIEZA_DE_BANCO`.
	var codigo := _codigo_escena()
	var re := RegEx.new()
	re.compile("_golpe_mesa\\(\"([a-z_0-9]+)\"|\"(?:targets|escudos|exvotos)\": \"([a-z_0-9]+)\"| else \"([a-z_0-9]+)\",")
	var pedidos := PackedStringArray()
	var desconocidos := PackedStringArray()
	for m in re.search_all(codigo):
		for g in range(1, 4):
			var n := m.get_string(g)
			if n != "":
				pedidos.append(n)
				if not (n in SonidoNoche.MESA_CRIPTA):
					desconocidos.append(n)
	_comprobar("los golpes que pide la escena por su nombre existen todos (%d pedidos, al menos 13)" % pedidos.size(),
		pedidos.size() >= 13 and desconocidos.is_empty(), "desconocidos %s · pedidos %s" % [str(desconocidos), str(pedidos)])
	# (Hueco 3c de D6.) El lanzador y la bola nueva no tienen señal: los pide
	# `_physics_process` por su nombre. Si se quita uno, ninguna otra cosa lo nota.
	var fisica := _cuerpo(codigo, "_physics_process(")
	_comprobar("la escena pide el lanzador y la bola nueva desde _physics_process",
		fisica.contains("_golpe_mesa(\"lanzador\"") and fisica.contains("_golpe_mesa(\"bola_nueva\""),
		"lanzador %s · bola_nueva %s" % [fisica.contains("_golpe_mesa(\"lanzador\""), fisica.contains("_golpe_mesa(\"bola_nueva\"")])

# ============================================================ LO QUE PIDE LA ESCENA (17-dic)

const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const PantallaPrueba := preload("res://cripta3d/prueba/pantalla_prueba.gd")
const RUTA_ESCENA_GD := "res://cripta3d/una_noche/una_noche.gd"
## Los estados de la prueba (`prueba.gd`, `enum Estado`), escritos a mano.
const QUIEN := 0
const JUGANDO := 3
const FIN := 6
## Las notas de los afinados, por número de bumper (0, 1, 2), escritas a mano.
const NOTAS_BRASERO := ["brasero_afinado_re4", "brasero_afinado_la4", "brasero_afinado_fa4"]
const NOTAS_INCENSARIO := ["incensario_afinado_sol5", "incensario_afinado_re6", "incensario_afinado_do6"]
## Qué suena al tumbar una diana de cada banco, por la clave del banco en la mesa.
const DIANA_DE_BANCO := {"targets": "lapida", "escudos": "escudo", "exvotos": "exvoto"}
## Un punto del ÁBSIDE y uno de la NAVE, para la bola.
const PUNTO_ABSIDE := Vector2(200.0, 300.0)
const PUNTO_NAVE := Vector2(200.0, 900.0)
const FPS := 60

## La copia que pide `--sustituir=res://…/una_noche.gd=RUTA` (vacío si no hay).
func _copia_escena() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sustituir="):
			var par := a.trim_prefix("--sustituir=")
			var corte := par.find("=", 6)
			if corte > 0 and par.substr(0, corte) == RUTA_ESCENA_GD:
				return par.substr(corte + 1)
	return ""

## El primer `--sustituir=` que esta sonda no sabe usar (vacío si no hay ninguno): con otro
## formato (el de la sonda de la escena, `--sustituir=RUTA`), otro guion que no es
## `una_noche.gd` o una copia que no existe. Si lo hay, la sonda para en rojo: probar el
## juego de verdad creyendo que se prueba la copia rota es un verde falso.
func _sustituir_mal() -> String:
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("--sustituir="):
			continue
		var par := a.trim_prefix("--sustituir=")
		var corte := par.find("=", 6)
		if corte <= 0 or par.substr(0, corte) != RUTA_ESCENA_GD or not FileAccess.file_exists(par.substr(corte + 1)):
			return a
	return ""

## El código de la escena (o el de la copia rota, con `--sustituir=`), SIN comentarios: una
## línea comentada no es código y no puede contar como si lo fuera (revisión del 17-dic).
func _codigo_escena() -> String:
	var copia := _copia_escena()
	return _sin_comentarios(FileAccess.get_file_as_string(copia if copia != "" else RUTA_ESCENA_GD))

## `codigo` sin comentarios: de cada línea se quita desde el primer «#» que no va dentro de
## unas comillas. Las líneas se quedan (vacías si eran solo comentario).
## Va línea a línea: no conoce los textos de triples comillas que ocupan varias líneas (un
## «#» dentro de uno cortaría su línea). A 17-dic, `una_noche.gd` no tiene ninguno.
func _sin_comentarios(codigo: String) -> String:
	var salida := PackedStringArray()
	for linea in codigo.split("\n"):
		var comillas := ""
		var corte := -1
		var k := 0
		while k < linea.length():
			var c := linea[k]
			if comillas != "":
				if c == "\\":
					k += 1
				elif c == comillas:
					comillas = ""
			elif c == "\"" or c == "'":
				comillas = c
			elif c == "#":
				corte = k
				break
			k += 1
		salida.append(linea.substr(0, corte) if corte >= 0 else linea)
	return "\n".join(salida)

## El texto de una función del código: desde su `func` hasta la siguiente.
func _cuerpo(codigo: String, cabecera: String) -> String:
	var i := codigo.find("\nfunc " + cabecera)
	if i < 0:
		return ""
	var j := codigo.find("\nfunc ", i + 1)
	return codigo.substr(i, (j - i) if j > 0 else -1)

## Los argumentos de la primera llamada a `llamada` (que acaba en «(») en `texto`, cada
## uno como texto en una línea. Vacío si no está.
func _argumentos(texto: String, llamada: String) -> PackedStringArray:
	var args := PackedStringArray()
	var i := texto.find(llamada)
	if i < 0:
		return args
	var k := i + llamada.length()
	var prof := 1
	var actual := ""
	while k < texto.length():
		var c := texto[k]
		if c == "(" or c == "[":
			prof += 1
		elif c == ")" or c == "]":
			prof -= 1
			if prof == 0:
				break
		if c == "," and prof == 1:
			args.append(actual.replace("\n", " ").replace("\t", " ").replace("\\", " ").strip_edges())
			actual = ""
		else:
			actual += c
		k += 1
	args.append(actual.replace("\n", " ").replace("\t", " ").replace("\\", " ").strip_edges())
	return args

## Cuántas veces se llama a `llamada` en líneas de código (no en comentarios).
func _veces_en_codigo(codigo: String, llamada: String) -> int:
	return _sin_comentarios(codigo).count(llamada)

## La escena suelta: `una_noche.gd` (o su copia) sin árbol, con una mesa grande de
## verdad y una pantalla suelta, para que sus funciones se puedan llamar.
func _escena_suelta(guion: GDScript, mesa: MesaGrande, vista: Node) -> Node:
	var esc: Node = guion.new()
	esc.set("mesa", mesa)
	esc.set("_mesa_p", mesa)
	esc.set("_vista", vista)
	return esc

func _guion_escena() -> GDScript:
	var copia := _copia_escena()
	if copia != "":
		var g := load(copia) as GDScript
		if g != null and g.can_instantiate():
			g.take_over_path(RUTA_ESCENA_GD)
			print("probar_sonido: %s → %s" % [RUTA_ESCENA_GD, copia])
			return g
		return null
	var propio := load(RUTA_ESCENA_GD) as GDScript
	return propio if propio != null and propio.can_instantiate() else null

## Pone la bola más baja (la única) viva en `q`.
func _bola_en(mesa: MesaGrande, q: Vector2) -> void:
	var b = mesa.bola_en_peligro()
	b.viva = true
	b.pos = q

func _escena() -> void:
	var guion := _guion_escena()
	_comprobar("la escena (una_noche.gd) carga", guion != null)
	if guion == null:
		return
	var codigo := _codigo_escena()
	var mesa := MesaGrande.new()
	var vista: Node = PantallaPrueba.new()
	var esc := _escena_suelta(guion, mesa, vista)
	# Conecta las señales como al abrirse; luego habla por NUESTRO sonido. En la portada
	# (QUIEN) la prueba de siempre no hace nada con los golpes; los de la demo, sí.
	esc.set("_estado", QUIEN)
	esc.call("_conectar_prueba")
	esc.set("_son", _s)
	esc.set("sonido", _s)
	_s.callar_todo()
	_s.mudo = false
	_s.cripta = true
	_s.mesa_cripta = true
	_s.braseros_afinados = false
	_s.tope_rafaga = 3

	# --- HUECO 3: qué pieza suena con qué golpe, por las señales de la mesa
	for afinados in [false, true]:
		_s.braseros_afinados = afinados
		var mal := PackedStringArray()
		var zonas := PackedStringArray()
		for i in mesa.bumpers.size():
			var q: Vector2 = mesa.bumpers[i]
			var zona: String = mesa.zona_de(q)
			zonas.append(zona)
			var quiere := ""
			if zona == "abside":
				quiere = NOTAS_INCENSARIO[i % 3] if afinados else "incensario_sin_nota"
			else:
				quiere = NOTAS_BRASERO[i % 3] if afinados else "brasero_sin_nota"
			_limpiar_tope()
			mesa.bumper_golpeado.emit(q, 1.0)
			if _oido() != quiere:
				mal.append("bumper %d (%s): «%s», quiere «%s»" % [i, zona, _oido(), quiere])
		_comprobar("escena: cada bumper suena con su pieza, braseros en la nave e incensarios en el ÁBSIDE (%s notas)" % ("con" if afinados else "sin"),
			mal.is_empty() and zonas.has("abside") and zonas.has("nave"), "%s · zonas %s" % [str(mal), str(zonas)])
	_s.braseros_afinados = false
	_limpiar_tope()
	mesa.slingshot_golpeado.emit(Vector2(100.0, 1100.0), 1.0)
	mesa.slingshot_golpeado.emit(Vector2(300.0, 1100.0), 1.0)
	_comprobar("escena: las dos gomas a la vez suenan «goma», cada una la suya", _oido() == "goma,goma", _oido())
	_limpiar_tope()
	mesa.poste_golpeado.emit(mesa.postes[0], 1.0)
	_comprobar("escena: un poste suena «poste»", _oido() == "poste", _oido())
	var bancos_mal := PackedStringArray()
	for b in mesa.bancos.size():
		var clave := str((mesa.info_bancos[b] as Dictionary).get("clave", ""))
		_limpiar_tope()
		mesa.target_abatido.emit(Vector2(100.0, 900.0), b)
		if _oido() != str(DIANA_DE_BANCO.get(clave, "?")):
			bancos_mal.append("banco %d (%s): «%s»" % [b, clave, _oido()])
	_comprobar("escena: una diana de cada banco suena con lo suyo (lápida, escudo, exvoto; %d bancos)" % mesa.bancos.size(),
		bancos_mal.is_empty() and mesa.bancos.size() == 3, str(bancos_mal))
	_limpiar_tope()
	mesa.girador_girado.emit(mesa.giradores[0], 0, 1.0)
	_comprobar("escena: un torno suena «torno»", _oido() == "torno", _oido())
	_limpiar_tope()
	mesa.platillo_capturado.emit(Vector2(100.0, 900.0), 1 - MesaGrande.PLATILLO_RELICARIO)
	_s._process(0.5)
	mesa.platillo_capturado.emit(Vector2(100.0, 900.0), MesaGrande.PLATILLO_RELICARIO)
	_comprobar("escena: el platillo de siempre suena «sarcofago» y el del relicario «relicario»",
		_oido() == "sarcofago,relicario", _oido())
	var railes_mal := PackedStringArray()
	for i in mesa.rampas.size():
		var nombre: String = mesa.rampas[i].nombre
		var quiere := "saque" if nombre == "lanzadera" else ("sumidero" if nombre.begins_with("sumidero") else "rail_entrar")
		_limpiar_tope()
		mesa.rampa_entrada.emit(Vector2(100.0, 900.0), i)
		if _oido() != quiere:
			railes_mal.append("%s: «%s», quiere «%s»" % [nombre, _oido(), quiere])
	_comprobar("escena: entrar en cada raíl suena a lo suyo (saque, sumidero o rail_entrar; %d raíles)" % mesa.rampas.size(),
		railes_mal.is_empty() and mesa.rampas.size() >= 3, str(railes_mal))

	# --- HUECO 4: una hora y el alba con el sonido de cripta, por las señales de la noche
	var r: Object = esc.get("_reglas")
	esc.set("_estado", JUGANDO)
	esc.set("_tramo", {"modo": "noche", "clave": "noche1"})
	_bola_en(mesa, PUNTO_NAVE)
	_s.callar_todo()
	_vacio()
	r.emit_signal("campana_tocada", "cometa", 1000.0, 10.0)
	_comprobar("escena: un toque sin hora da su campanada y deja el chorro esperando",
		_oido() == "campanada_mediana" and _s.chorro_pendiente() == "chorro_mediano", "%s · chorro «%s»" % [_oido(), _s.chorro_pendiente()])
	_s.callar_todo()
	_vacio()
	r.emit_signal("hora_cumplida", 2)
	var agache_hora: float = _s.agache_ahora()
	r.emit_signal("campana_tocada", "cometa", 1000.0, 10.0)
	_comprobar("escena: un toque que cumple la hora 2 da «hora» y dos campanadas por dar, sin campanada suelta ni chorro, y el golpe de la hora no agacha",
		_oido() == "hora" and _s.campanadas_por_dar() == 2 and _s.chorro_pendiente() == "" and agache_hora == 0.0 and _s.agache_ahora() == 0.0,
		"%s · por dar %d · chorro «%s» · agache %s / %s" % [_oido(), _s.campanadas_por_dar(), _s.chorro_pendiente(), agache_hora, _s.agache_ahora()])
	var alba: int = int(r.get("horas_alba"))
	r.emit_signal("hora_cumplida", alba)
	r.emit_signal("amanece")
	r.emit_signal("campana_tocada", "cometa", 1000.0, 10.0)
	_comprobar("escena: al alba (hora %d) se corta la cola de la hora de antes y suena el alba, sin campanada suelta ni chorro" % alba,
		_oido() == "hora,alba" and _s.campanadas_por_dar() == 0 and not _s._propios_noche["hora"].playing
			and _s.chorro_pendiente() == "" and _s.agache_ahora() == 0.0,
		"%s · por dar %d · chorro «%s» · agache %s" % [_oido(), _s.campanadas_por_dar(), _s.chorro_pendiente(), _s.agache_ahora()])
	_s.callar_todo()
	_vacio()
	r.emit_signal("campana_tocada", "cometa", 1000.0, 10.0)
	r.emit_signal("vela_apagada")
	_comprobar("escena: si la vela se apaga antes del medio segundo, el chorro que esperaba no suena",
		_s.chorro_pendiente() == "" and _oido() == "campanada_mediana,vela_apagada", "%s · chorro «%s»" % [_oido(), _s.chorro_pendiente()])
	_s.callar_todo()
	esc.set("_estado", QUIEN)
	esc.free()

	# --- HUECOS 1, 2 y 5: lo que `_process` le pasa al sonido cada fotograma. Se leen del
	# código los argumentos de `mirar_sala` y `mirar_campana`, y se evalúan DENTRO de la
	# escena (un guion hijo suyo con esas mismas expresiones) con la noche puesta a mano.
	var proceso := _cuerpo(codigo, "_process(")
	var param := proceso.get_slice("(", 1).get_slice(":", 0).strip_edges() if proceso != "" else ""
	var a_sala := _argumentos(proceso, "_son.mirar_sala(")
	var a_campana := _argumentos(proceso, "_son.mirar_campana(")
	_comprobar("escena: _process pregunta a mirar_sala (2 datos) y a mirar_campana (4) cada fotograma",
		a_sala.size() == 2 and a_campana.size() == 4 and param != "", "sala %s · campana %s · delta «%s»" % [str(a_sala), str(a_campana), param])
	_comprobar("escena: mirar_campana y mirar_sala se llaman UNA vez en todo el código (una por fotograma)",
		_veces_en_codigo(codigo, "mirar_campana(") == 1 and _veces_en_codigo(codigo, "mirar_sala(") == 1,
		"mirar_campana %d · mirar_sala %d" % [_veces_en_codigo(codigo, "mirar_campana("), _veces_en_codigo(codigo, "mirar_sala(")])
	if a_sala.size() != 2 or a_campana.size() != 4 or param == "":
		vista.free()
		return
	var hijo := GDScript.new()
	hijo.source_code = "extends \"%s\"\n\nfunc _sonda_sala() -> Array:\n\treturn [%s]\n\nfunc _sonda_campana(%s: float) -> Array:\n\treturn [%s]\n" % [
		RUTA_ESCENA_GD, ", ".join(a_sala), param, ", ".join(a_campana)]
	var err := hijo.reload()
	_comprobar("escena: los argumentos de _process se pueden evaluar", err == OK, "error %d · %s" % [err, hijo.source_code])
	if err != OK:
		vista.free()
		return
	var g := _escena_suelta(hijo, mesa, vista)
	var rg: Object = g.get("_reglas")
	g.set("_tramo", {"modo": "noche", "clave": "noche1"})
	_s.callar_todo()

	# HUECO 1: la llama, con la vela encendida (y no en el fin ni sin noche); el aire, siempre.
	var casos_sala := [
		# [estado, encendida, terminada, llama que quiere, qué es]
		[JUGANDO, true, false, true, "jugando con la vela encendida"],
		[JUGANDO, false, false, false, "jugando con la vela sin encender"],
		[JUGANDO, true, true, false, "con la vela apagada (terminada)"],
		[FIN, true, true, false, "con el cartel del final"],
		[QUIEN, false, false, false, "en la portada"],
	]
	var sala_mal := PackedStringArray()
	for c in casos_sala:
		g.set("_estado", int(c[0]))
		rg.set("encendida", bool(c[1]))
		rg.set("terminada", bool(c[2]))
		var a: Array = g.call("_sonda_sala")
		_s.mirar_sala(bool(a[0]), bool(a[1]))
		if bool(a[1]) != bool(c[3]) or not bool(a[0]) or _s.bucle_suena("llama_bucle") != bool(c[3]) or not _s.bucle_suena("aire_sala_bucle"):
			sala_mal.append("%s: pide %s → llama %s, aire %s" % [c[4], str(a), _s.bucle_suena("llama_bucle"), _s.bucle_suena("aire_sala_bucle")])
	_comprobar("escena: la llama suena justo con la vela encendida jugando, calla al apagarse y en el fin, y el aire suena siempre",
		sala_mal.is_empty(), "; ".join(sala_mal))
	_s.callar_todo()

	# HUECOS 2 y 5: la campana lista, la bola arriba o abajo, el saque y el delta.
	var d := 1.0 / FPS
	g.set("_estado", JUGANDO)
	rg.set("terminada", false)
	rg.set("armada", true)
	rg.set("en_saque", false)
	_bola_en(mesa, PUNTO_ABSIDE)
	var arr: Array = g.call("_sonda_campana", 0.0123)
	_bola_en(mesa, PUNTO_NAVE)
	var aba: Array = g.call("_sonda_campana", 0.0123)
	rg.set("en_saque", true)
	var saq: Array = g.call("_sonda_campana", 0.0123)
	rg.set("en_saque", false)
	rg.set("armada", false)
	var sin: Array = g.call("_sonda_campana", 0.0123)
	rg.set("armada", true)
	rg.set("terminada", true)
	var ter: Array = g.call("_sonda_campana", 0.0123)
	rg.set("terminada", false)
	_comprobar("escena: a mirar_campana le llega «arriba» con la bola en el ÁBSIDE y no en la NAVE",
		bool(arr[2]) and not bool(aba[2]), "ÁBSIDE %s · NAVE %s" % [str(arr), str(aba)])
	_comprobar("escena: a mirar_campana le llegan la campana lista (no sin armar ni con la vela apagada) y el saque",
		bool(aba[0]) and not bool(sin[0]) and not bool(ter[0]) and bool(saq[1]) and not bool(aba[1]),
		"lista %s · sin armar %s · apagada %s · saque %s" % [str(aba), str(sin), str(ter), str(saq)])
	_comprobar("escena: a mirar_campana le llega el delta del fotograma tal cual",
		is_equal_approx(float(arr[3]), 0.0123) and is_equal_approx(float(aba[3]), 0.0123), "%s · %s" % [arr[3], aba[3]])
	# De punta a punta, fotograma a fotograma (60 por segundo, sin reloj): con la llamada a
	# 2 s y llamada_arriba = false, arriba no llama nunca en 5 s y abajo llama a los 2 s.
	_s.llamada_cada_s = 2.0
	_s.llamada_arriba = false
	_s.mirar_campana(false, false, false, d)
	_bola_en(mesa, PUNTO_ABSIDE)
	var l0: int = _s.llamadas
	for _f in 5 * FPS:
		var a: Array = g.call("_sonda_campana", d)
		_s.mirar_campana(bool(a[0]), bool(a[1]), bool(a[2]), float(a[3]))
	var arriba_llamo: int = _s.llamadas - l0
	_s.mirar_campana(false, false, false, d)
	_bola_en(mesa, PUNTO_NAVE)
	l0 = _s.llamadas
	var primera := -1
	for f in 5 * FPS:
		var a: Array = g.call("_sonda_campana", d)
		_s.mirar_campana(bool(a[0]), bool(a[1]), bool(a[2]), float(a[3]))
		if primera < 0 and _s.llamadas > l0:
			primera = f + 1
	_comprobar("escena: con llamada_arriba = false, la bola en el ÁBSIDE con la campana lista no llama en 5 s",
		arriba_llamo == 0, "%d llamadas" % arriba_llamo)
	_comprobar("escena: con la bola en la NAVE, la llamada llega a los 2 s, ni antes ni después (fotograma %d de 60 por segundo)" % primera,
		primera >= 2 * FPS - 1 and primera <= 2 * FPS + 1, str(primera))
	_s.llamada_arriba = true
	_s.mirar_campana(false, false, false, d)
	_bola_en(mesa, PUNTO_ABSIDE)
	l0 = _s.llamadas
	for _f in 3 * FPS:
		var a: Array = g.call("_sonda_campana", d)
		_s.mirar_campana(bool(a[0]), bool(a[1]), bool(a[2]), float(a[3]))
	_comprobar("escena: y con llamada_arriba = true, arriba sí llama (1 en 3 s)", _s.llamadas - l0 == 1, str(_s.llamadas - l0))
	_s.llamada_cada_s = 8.0
	_s.callar_todo()
	g.set("_estado", QUIEN)
	g.free()
	vista.free()
	_s.cripta = false
	_s.mesa_cripta = false

# ============================================================ LAS OPCIONES DEL SONIDO (17-dic)

## Las cinco opciones de `[sonido]` del 17-dic (`agache_hora`, `aire_calla_al_final`,
## `primera_bola_suena`, `dianas_sueltas`, `campanada_por_valor`): que de serie (false)
## todo queda como antes, que encendidas hacen lo que dice numeros.cfg, y los bordes. Lo
## del sonido se mira en `_s`; lo de la escena, con `una_noche.gd` suelta, como `_escena()`.
## La primera bola no se puede mirar aquí (la sirve `_preparar_mesa`, que necesita la
## escena entera): la mira el bloque (24) de `sonda_una_noche.gd`.
func _opciones() -> void:
	_s.callar_todo()
	_s.mudo = false
	_s.cripta = true
	_s.mesa_cripta = true
	_s.agache_db = -8.0
	_s.sala_db = 0.0
	_s.mesa_db = 0.0
	_comprobar("(17-dic) las cinco opciones nacen en false",
		not _s.agache_hora and not _s.aire_calla_al_final and not _s.primera_bola_suena
		and not _s.dianas_sueltas and not _s.campanada_por_valor)

	# --- agache_hora (pregunta 47)
	for nombre in ["hora", "alba"]:
		for encendida in [false, true]:
			_s.callar_todo()
			_s.agache_hora = encendida
			# El golpe del 2D suena solo sin la mesa de cripta; el agache llega a los dos.
			_s.mesa_cripta = false
			_s.reproducir("bumper")
			var v2d := _voz_mesa()
			_s.mesa_cripta = true
			_limpiar_tope()
			_s.golpe_mesa("lapida", "l")
			var vnueva := _voz_mesa_nueva()
			_s.mirar_sala(true, true)
			_vacio()
			_s.reproducir(nombre)
			var baja := -8.0 if encendida else 0.0
			_comprobar("(17-dic) agache_hora = %s: con «%s» la mesa %s (2D y nueva; el aire y la llama no)" % [encendida, nombre, "baja -8" if encendida else "no baja"],
				_oido() == nombre and _s.agache_ahora() == baja
				and is_equal_approx(v2d.volume_db, _db_mesa("bumper") + baja)
				and is_equal_approx(vnueva.volume_db, -6.9 + baja)
				and is_equal_approx(_s._v_aire.volume_db, -22.9) and is_equal_approx(_s._v_llama.volume_db, -22.6),
				"%s · agache %s · 2D %s · nueva %s · aire %s · llama %s" % [_oido(), _s.agache_ahora(), v2d.volume_db,
				vnueva.volume_db, _s._v_aire.volume_db, _s._v_llama.volume_db])
	# Con la opción, los mismos tiempos que la campanada: entero 0,4 s y de vuelta en 0,4 s más.
	_s.callar_todo()
	_s.agache_hora = true
	_s.mesa_cripta = false
	_s.reproducir("bumper")
	var vt := _voz_mesa()
	_s.reproducir("hora")
	_s._process(0.39)
	var a1: float = _s.agache_ahora()
	_s._process(0.21)
	var a2: float = _s.agache_ahora()
	_s._process(0.25)
	var a3: float = _s.agache_ahora()
	_comprobar("(17-dic) agache_hora: a los 0,39 s entero, a los 0,6 s a medio volver, a los 0,85 s de vuelta",
		a1 == -8.0 and a2 > -8.0 and a2 < 0.0 and a3 == 0.0 and is_equal_approx(vt.volume_db, _db_mesa("bumper")),
		"%s · %s · %s · %s" % [a1, a2, a3, vt.volume_db])
	# Bordes: sin cripta no agacha nada (como las campanadas); con agache_db = 0, tampoco.
	_s.callar_todo()
	_s.cripta = false
	_s.reproducir("hora")
	_comprobar("(17-dic) agache_hora con cripta = false: la hora no agacha", _s.agache_ahora() == 0.0, str(_s.agache_ahora()))
	_s.cripta = true
	_s.callar_todo()
	_s.agache_db = 0.0
	_s.reproducir("bumper")
	vt = _voz_mesa()
	_s.reproducir("alba")
	_comprobar("(17-dic) agache_hora con agache_db = 0: el alba no baja nada", is_equal_approx(vt.volume_db, _db_mesa("bumper")), str(vt.volume_db))
	_s.agache_db = -8.0
	_s.mesa_cripta = true
	# Y lo de siempre sigue: la vela no agacha, aunque la opción esté encendida.
	_s.callar_todo()
	_s.reproducir("vela_apagada")
	_comprobar("(17-dic) agache_hora no toca lo demás: la vela no agacha", _s.agache_ahora() == 0.0, str(_s.agache_ahora()))
	_s.agache_hora = false
	_s.callar_todo()

	# --- el aire que se funde (pregunta 35), en el sonido
	_s.mirar_sala(true, true)
	_s.mirar_sala(true, true)
	_comprobar("(17-dic) pedido siempre en true (lo de serie) el aire no se funde nunca",
		_s.bucle_suena("aire_sala_bucle") and not _s.aire_fundiendo() and is_equal_approx(_s._v_aire.volume_db, -22.9))
	_s.mirar_sala(false, false)
	var fundiendo: bool = _s.aire_fundiendo() and _s.bucle_suena("aire_sala_bucle")
	_s._process(0.5)
	var v_mitad: float = _s._v_aire.volume_db
	_s.mirar_sala(false, false)
	_s._process(0.49)
	var sigue: bool = _s.bucle_suena("aire_sala_bucle")
	_s._process(0.02)
	_comprobar("(17-dic) aire pedido en false: se funde (a 0,5 s, 6 dB menos), calla al segundo y la llama calla enseguida",
		fundiendo and is_equal_approx(v_mitad, -22.9 + linear_to_db(0.5)) and sigue
		and not _s.bucle_suena("aire_sala_bucle") and not _s.aire_fundiendo() and not _s.bucle_suena("llama_bucle"),
		"fundiendo %s · a medias %s · sigue a 0,99 s %s · a 1,01 s %s" % [fundiendo, v_mitad, sigue, _s.bucle_suena("aire_sala_bucle")])
	_s.mirar_sala(false, false)
	_comprobar("(17-dic) y callado, pedido en false no vuelve a sonar", not _s.bucle_suena("aire_sala_bucle") and not _s.aire_fundiendo())
	_vacio()
	_s.mirar_sala(true, false)
	_comprobar("(17-dic) pedido en true otra vez (otra noche), vuelve entero",
		_s.bucle_suena("aire_sala_bucle") and is_equal_approx(_s._v_aire.volume_db, -22.9) and _oido() == "aire_sala_bucle", _oido())
	# A medio fundir, pedido en true: vuelve a su volumen sin volver a arrancar.
	_s.mirar_sala(false, false)
	_s._process(0.3)
	_vacio()
	_s.mirar_sala(true, false)
	_comprobar("(17-dic) a medio fundir, pedido en true, vuelve a su volumen sin arrancar de nuevo",
		_s.bucle_suena("aire_sala_bucle") and not _s.aire_fundiendo() and is_equal_approx(_s._v_aire.volume_db, -22.9) and _oido() == "",
		"%s · %s" % [_s._v_aire.volume_db, _oido()])
	# Bordes: con mudo (la portada) se corta de golpe, como siempre; callar_todo acaba el fundido.
	_s.mirar_sala(false, false)
	_s.mudo = true
	_s.mirar_sala(false, false)
	_comprobar("(17-dic) a medio fundir, la portada (mudo) lo corta de golpe", not _s.bucle_suena("aire_sala_bucle") and not _s.aire_fundiendo())
	_s.mudo = false
	_s.mirar_sala(true, false)
	_s.mirar_sala(false, false)
	_s.callar_todo()
	_comprobar("(17-dic) callar_todo acaba el fundido", not _s.aire_fundiendo() and not _s.bucle_suena("aire_sala_bucle"))
	# En pausa el fundido se queda donde iba.
	_s.mirar_sala(true, false)
	_s.mirar_sala(false, false)
	_s._process(0.25)
	var v_antes_pausa: float = _s._v_aire.volume_db
	_s.pausar(true)
	_s._process(0.5)
	_s.mirar_sala(false, false)
	var v_en_pausa: float = _s._v_aire.volume_db
	_s.pausar(false)
	_comprobar("(17-dic) en pausa el fundido no avanza", is_equal_approx(v_en_pausa, v_antes_pausa) and _s.aire_fundiendo(),
		"%s · %s" % [v_antes_pausa, v_en_pausa])
	_s.callar_todo()

	# --- lo de la escena
	var guion := _guion_escena()
	_comprobar("(17-dic) la escena (una_noche.gd) carga", guion != null)
	if guion == null:
		return
	var mesa := MesaGrande.new()
	var vista: Node = PantallaPrueba.new()
	var esc := _escena_suelta(guion, mesa, vista)
	esc.set("_estado", QUIEN)
	esc.call("_conectar_prueba")
	esc.set("_son", _s)
	esc.set("sonido", _s)
	_s.callar_todo()
	_s.mudo = false
	_s.cripta = true
	_s.mesa_cripta = true
	_s.braseros_afinados = false
	_s.tope_rafaga = 3

	# --- dianas_sueltas (pregunta 45): dos dianas distintas del mismo banco, a la vez
	var de_banco := {}
	for k in mesa.targets.size():
		var b: int = mesa.targets[k].banco
		if not de_banco.has(b):
			de_banco[b] = []
		(de_banco[b] as Array).append(k)
	var banco := -1
	for b in de_banco:
		if (de_banco[b] as Array).size() >= 2:
			banco = int(b)
			break
	_comprobar("(17-dic) hay un banco con dos dianas o más", banco >= 0, str(de_banco))
	if banco >= 0:
		var k0: int = de_banco[banco][0]
		var k1: int = de_banco[banco][1]
		var q0: Vector2 = mesa.targets[k0].centro()
		var q1: Vector2 = mesa.targets[k1].centro()
		var otra_vez := {}
		for sueltas in [false, true]:
			_s.dianas_sueltas = sueltas
			_limpiar_tope()
			_vacio()
			mesa.target_abatido.emit(q0, banco)
			mesa.target_abatido.emit(q1, banco)
			var dos: int = _s.oidos.size()
			_limpiar_tope()
			_vacio()
			mesa.target_abatido.emit(q0, banco)
			mesa.target_abatido.emit(q0, banco)
			otra_vez[sueltas] = _s.oidos.size()
			_comprobar("(17-dic) dianas_sueltas = %s: dos dianas distintas del banco %d a la vez suenan %d vez/veces" % [sueltas, banco, 2 if sueltas else 1],
				dos == (2 if sueltas else 1), "%d · claves %s / %s" % [dos, esc.call("_clave_diana", q0, banco), esc.call("_clave_diana", q1, banco)])
		_comprobar("(17-dic) dianas_sueltas: la MISMA diana dos veces seguidas suena una vez, con y sin la opción",
			int(otra_vez[false]) == 1 and int(otra_vez[true]) == 1, str(otra_vez))
		_s.dianas_sueltas = false
		_comprobar("(17-dic) dianas_sueltas = false: la clave es la del banco («banco@%d»)" % banco,
			esc.call("_clave_diana", q1, banco) == "banco@%d" % banco, str(esc.call("_clave_diana", q1, banco)))
		_s.dianas_sueltas = true
		_comprobar("(17-dic) dianas_sueltas = true: cada diana, la suya («diana@%d» y «diana@%d»)" % [k0, k1],
			esc.call("_clave_diana", q0, banco) == "diana@%d" % k0 and esc.call("_clave_diana", q1, banco) == "diana@%d" % k1,
			"%s · %s" % [esc.call("_clave_diana", q0, banco), esc.call("_clave_diana", q1, banco)])
		# La décima sigue mandando: con tope 2, tres dianas distintas a la vez suenan dos.
		if (de_banco[banco] as Array).size() >= 3:
			_s.tope_rafaga = 2
			_limpiar_tope()
			_vacio()
			for kk in 3:
				mesa.target_abatido.emit(mesa.targets[int(de_banco[banco][kk])].centro(), banco)
			_comprobar("(17-dic) dianas_sueltas: el tope de la décima sigue (tope 2, tres dianas, suenan 2)", _s.oidos.size() == 2, _oido())
			_s.tope_rafaga = 3
		_s.dianas_sueltas = false

	# --- campanada_por_valor (pregunta 48): un toque sin hora con la vela en su tope
	var r: Object = esc.get("_reglas")
	esc.set("_estado", JUGANDO)
	esc.set("_tramo", {"modo": "noche", "clave": "noche1"})
	esc.set("_hora_en_toque", false)
	_bola_en(mesa, PUNTO_NAVE)
	r.set("con_vela", true)
	r.set("precio", 10.0)
	var tope: float = float(r.get("vela_tope"))
	# [vela tras el toque, soltado, segundos que entraron, opción, campanada, chorro, qué es]
	var casos := [
		[tope, 250.0, 1.0, false, "campanada_chica", "chorro_chico", "vela llena, toque de 25 s que deja 1: de serie, chica"],
		[tope, 250.0, 1.0, true, "campanada_grande", "chorro_grande", "lo mismo con la opción: grande (25 s)"],
		[tope, 120.0, 0.0, false, "campanada_chica", "", "vela ya llena, no entra nada: de serie, chica y sin chorro"],
		[tope, 120.0, 0.0, true, "campanada_mediana", "chorro_mediano", "lo mismo con la opción: mediana (12 s) con su chorro"],
		[tope - 50.0, 100.0, 10.0, true, "campanada_mediana", "chorro_mediano", "con la vela lejos del tope, la opción no cambia nada"],
		[tope, 30.0, 3.0, true, "campanada_chica", "chorro_chico", "con la opción, un toque que entra entero suena igual (3 s)"],
	]
	var toques_mal := PackedStringArray()
	for c in casos:
		_s.callar_todo()
		_vacio()
		_s.campanada_por_valor = bool(c[3])
		r.set("vela", float(c[0]))
		esc.set("_hora_en_toque", false)
		r.emit_signal("campana_tocada", "cometa", float(c[1]), float(c[2]))
		if _oido() != str(c[4]) or _s.chorro_pendiente() != str(c[5]):
			toques_mal.append("%s: «%s» y chorro «%s»" % [c[6], _oido(), _s.chorro_pendiente()])
	_comprobar("(17-dic) campanada_por_valor: la campanada y el chorro, por lo que entra (de serie) o por lo que vale (con la vela en su tope)",
		toques_mal.is_empty(), "; ".join(toques_mal))
	# Un toque que cumple la hora sigue sin campanada suelta ni chorro, con la opción.
	_s.callar_todo()
	_vacio()
	r.set("vela", tope)
	r.emit_signal("hora_cumplida", 1)
	r.emit_signal("campana_tocada", "cometa", 250.0, 1.0)
	_comprobar("(17-dic) campanada_por_valor: un toque que cumple la hora sigue sin campanada suelta ni chorro",
		_oido() == "hora" and _s.chorro_pendiente() == "", "%s · chorro «%s»" % [_oido(), _s.chorro_pendiente()])
	_s.campanada_por_valor = false
	# Sin cripta la campanada también va por lo que vale (el chorro no existe sin cripta).
	_s.callar_todo()
	_vacio()
	_s.cripta = false
	_s.campanada_por_valor = true
	r.set("vela", tope)
	esc.set("_hora_en_toque", false)
	r.emit_signal("campana_tocada", "cometa", 250.0, 1.0)
	_comprobar("(17-dic) campanada_por_valor con cripta = false: campanada grande, sin chorro",
		_oido() == "campanada_grande" and _s.chorro_pendiente() == "", "%s · chorro «%s»" % [_oido(), _s.chorro_pendiente()])
	_s.campanada_por_valor = false
	_s.cripta = true

	# --- agache_hora en la escena: el golpe de la hora cumplida (no la del alba) agacha
	_s.callar_todo()
	_vacio()
	_s.agache_hora = true
	r.emit_signal("hora_cumplida", 1)
	_comprobar("(17-dic) agache_hora en la escena: la hora cumplida agacha la mesa", _oido() == "hora" and _s.agache_ahora() == -8.0,
		"%s · %s" % [_oido(), _s.agache_ahora()])
	_s.callar_todo()
	_vacio()
	r.emit_signal("amanece")
	_comprobar("(17-dic) agache_hora en la escena: el alba agacha la mesa", _oido() == "alba" and _s.agache_ahora() == -8.0,
		"%s · %s" % [_oido(), _s.agache_ahora()])
	_s.agache_hora = false
	_s.callar_todo()
	esc.set("_estado", QUIEN)
	esc.free()

	# --- aire_calla_al_final en la escena: lo que `_process` le pasa a mirar_sala
	var codigo := _codigo_escena()
	var a_sala := _argumentos(_cuerpo(codigo, "_process("), "_son.mirar_sala(")
	if a_sala.size() != 2:
		_comprobar("(17-dic) _process pregunta a mirar_sala con 2 datos", false, str(a_sala))
		vista.free()
		return
	var hijo := GDScript.new()
	hijo.source_code = "extends \"%s\"\n\nfunc _sonda_aire() -> bool:\n\treturn %s\n" % [RUTA_ESCENA_GD, a_sala[0]]
	var err := hijo.reload()
	_comprobar("(17-dic) el primer dato de mirar_sala se puede evaluar", err == OK, "error %d · %s" % [err, a_sala[0]])
	if err != OK:
		vista.free()
		return
	var g := _escena_suelta(hijo, mesa, vista)
	g.set("_son", _s)
	g.set("_tramo", {"modo": "noche", "clave": "noche1"})
	# [estado, cartel del final en pantalla, opción, aire que quiere, qué es]
	var casos_aire := [
		[JUGANDO, false, false, true, "jugando, de serie"],
		[FIN, false, false, true, "fin con la sala a oscuras, de serie"],
		[FIN, true, false, true, "cartel del final, de serie (como hoy: el aire sigue)"],
		[QUIEN, false, false, true, "portada, de serie"],
		[JUGANDO, false, true, true, "jugando, con la opción"],
		[FIN, false, true, true, "fin con la sala a oscuras (antes del cartel), con la opción"],
		[FIN, true, true, false, "cartel del final, con la opción: el aire calla"],
		[QUIEN, false, true, true, "portada, con la opción (ahí el sonido ya está mudo)"],
	]
	var aire_mal := PackedStringArray()
	for c in casos_aire:
		g.set("_estado", int(c[0]))
		g.set("_fin_cartel", bool(c[1]))
		_s.aire_calla_al_final = bool(c[2])
		var pide: bool = g.call("_sonda_aire")
		if pide != bool(c[3]):
			aire_mal.append("%s: pide %s" % [c[4], pide])
	_comprobar("(17-dic) aire_calla_al_final: la escena pide el aire siempre, salvo con la opción y el cartel del final",
		aire_mal.is_empty(), "; ".join(aire_mal))
	# Y sin sonido (la escena antes de montarlo), el aire se pide como siempre.
	g.set("_son", null)
	g.set("_estado", FIN)
	g.set("_fin_cartel", true)
	_comprobar("(17-dic) aire_calla_al_final sin sonido montado: pide el aire, sin romperse", bool(g.call("_sonda_aire")))
	_s.aire_calla_al_final = false
	g.set("_estado", QUIEN)
	g.free()
	vista.free()
	_s.callar_todo()
	_s.cripta = false
	_s.mesa_cripta = false

# ============================================================ LAS MEJORAS (22-dic)

## Lo que duran los de las mejoras (s), medido en lo que saca `sonidos_cripta.py`.
const DURACIONES_MEJORAS := {
	"oferta_abierta": 2.250, "mejora_cogida": 2.200, "brasero_seguido": 0.850, "fila_de_huesos": 1.850,
	"gota_sube": 1.350, "gota_no_cabe": 0.820, "mision_cumplida": 2.750, "cera_ganada": 0.620,
	"tercera_campanada": 2.300, "cuenco_lleno": 2.450, "cuenco_gastado": 1.450,
	"fuelle_sopla": 0.820, "pabilo_guarda": 0.900,
}
## Su nivel en el juego (dB), escrito aquí A MANO.
const NIVELES_MEJORAS := {
	"oferta_abierta": -6.0, "mejora_cogida": -4.0, "brasero_seguido": -10.0, "fila_de_huesos": -4.0,
	"gota_sube": -8.0, "gota_no_cabe": -9.0, "mision_cumplida": -3.0, "cera_ganada": -6.0,
	"tercera_campanada": -3.0, "cuenco_lleno": -9.5, "cuenco_gastado": -10.0,
	"fuelle_sopla": -12.0, "pabilo_guarda": -13.0,
}
## Los reproductores que hay sin las mejoras (los de la mesa, 14 y 5; alba y hora, 2; campanas, 8;
## vela, 2; lo que enseña, 4; granos, 4; golpes de mesa, 14; aire y llama, 2), escrito a mano.
const REPRODUCTORES_DE_SIEMPRE := 55

## El reproductor de las mejoras que acaba de sonar.
func _voz_mejora() -> AudioStreamPlayer:
	return _s._rueda_mejoras[(_s._sig_mejora - 1 + _s._rueda_mejoras.size()) % _s._rueda_mejoras.size()]

func _voz_seguido() -> AudioStreamPlayer:
	return _s._rueda_seguidos[(_s._sig_seguido - 1 + _s._rueda_seguidos.size()) % _s._rueda_seguidos.size()]

## Pasa `segundos` a mano, a 60 por segundo, y devuelve [[segundo, nombre], ...] de lo que sonó.
func _pasar(segundos: float) -> Array:
	var hechos: Array = []
	var visto: int = _s.oidos.size()
	for f in int(round(segundos * FPS)):
		_s._process(1.0 / FPS)
		while visto < _s.oidos.size():
			hechos.append([float(f + 1) / FPS, _s.oidos[visto]])
			visto += 1
	return hechos

## Los nombres de `hechos` que son de las mejoras, y sus segundos.
func _de_mejoras(hechos: Array) -> Array:
	return hechos.filter(func(h: Array) -> bool: return h[1] in SonidoNoche.SONIDOS_MEJORAS)

## Llama a los diez métodos de las mejoras.
func _pedir_todas() -> void:
	_s.oferta_abierta()
	_s.mejora_cogida("braseros")
	_s.oferta_abierta()
	_s.brasero_seguido(4)
	_s.fila_de_huesos()
	_s.gota_de_cera(12.0)
	_s.gota_de_cera(0.0)
	_s.mision_cumplida()
	_s.cera_ganada(3)
	_s.tercera_campanada()
	_s.cuenco(true)
	_s.cuenco(false)
	for mejora in ["braseros", "lapidas", "vela", "cuenco", "fuelle", "pabilo", "tres_golpes"]:
		_s.mejora_actua(mejora, 3.0, true)

func _mejoras() -> void:
	_s.callar_todo()
	_s.mudo = false
	_s.cripta = false
	_s.mesa_cripta = false
	_vacio()
	# --- de serie: nada
	_comprobar("(mejoras) de serie, apagadas y a 0 dB", not _s.mejoras_suena and _s.mejoras_db == 0.0)
	for con_cripta in [false, true]:
		_s.cripta = con_cripta
		_s.mesa_cripta = con_cripta
		_pedir_todas()
		var esperan: PackedStringArray = _s.mejoras_esperando()
		_pasar(3.0)
		_comprobar("(mejoras) apagadas (cripta = %s): los diez métodos no suenan, no esperan, no cargan y no crean reproductores" % con_cripta,
			_s.oidos.size() == 0 and esperan.is_empty() and _s._mejoras.is_empty() and _s.get_child_count() == REPRODUCTORES_DE_SIEMPRE,
			"%s · esperan %s · wav %d · reproductores %d" % [_oido(), esperan, _s._mejoras.size(), _s.get_child_count()])
	_s.cripta = false
	_s.mesa_cripta = false

	# --- encendidas: los trece wav, cargados una vez, y sus reproductores
	_s.mejoras_suena = true
	_comprobar("(mejoras) encendidas: trece sonidos y nueve reproductores más",
		SonidoNoche.SONIDOS_MEJORAS.size() == 13 and _s._mejoras.size() == 13 and _s.get_child_count() == REPRODUCTORES_DE_SIEMPRE + 9,
		"%d · %d · %d" % [SonidoNoche.SONIDOS_MEJORAS.size(), _s._mejoras.size(), _s.get_child_count()])
	_s.mejoras_suena = false
	_s.mejoras_suena = true
	_comprobar("(mejoras) apagar y volver a encender no crea más reproductores",
		_s.get_child_count() == REPRODUCTORES_DE_SIEMPRE + 9, str(_s.get_child_count()))
	for nombre in SonidoNoche.SONIDOS_MEJORAS:
		var st := _s._mejoras.get(nombre) as AudioStreamWAV
		_comprobar("(mejoras) carga %s" % nombre, st != null)
		if st == null:
			continue
		var previsto: float = DURACIONES_MEJORAS[nombre]
		_comprobar("(mejoras) dura lo previsto %s, y no es bucle" % nombre,
			absf(st.get_length() - previsto) <= previsto * 0.1 and st.loop_mode == AudioStreamWAV.LOOP_DISABLED,
			"%.3f s, previsto %.3f" % [st.get_length(), previsto])
		_comprobar("(mejoras) %s: a su nivel (escrito a mano)" % nombre,
			is_equal_approx(float((SonidoNoche.AJUSTES_MEJORAS[nombre] as Dictionary)["db"]), float(NIVELES_MEJORAS[nombre])))
		# El fichero: pico a -3 dBFS, ni vacío ni a tope, y empieza y acaba en cero.
		var m := _medir_wav(nombre)
		_comprobar("(mejoras) %s: pico a -3 dBFS, ni silencio ni saturación, y empieza y acaba en cero" % nombre,
			absf(float(m["pico"]) + 3.0) < 0.1 and float(m["media"]) > -32.0 and float(m["suena"]) > 0.15
			and int(m["primera"]) == 0 and int(m["ultima"]) == 0, str(m))

	# --- cada método pide el suyo y nada más; los que no esperan, al momento
	var al_momento := {
		"mejora_cogida": func() -> void: _s.mejora_cogida("vela"),
		"fila_de_huesos": func() -> void: _s.fila_de_huesos(),
		"mision_cumplida": func() -> void: _s.mision_cumplida(),
		"tercera_campanada": func() -> void: _s.tercera_campanada(),
		"cuenco_lleno": func() -> void: _s.cuenco(true),
		"cuenco_gastado": func() -> void: _s.cuenco(false),
		"fuelle_sopla": func() -> void: _s.mejora_actua("fuelle", 0.4),
		"pabilo_guarda": func() -> void: _s.mejora_actua("pabilo", 0.0),
	}
	for nombre: String in al_momento:
		_s.callar_todo()
		_vacio()
		(al_momento[nombre] as Callable).call()
		var v := _voz_mejora()
		var bien: bool = _oido() == nombre and v.playing and v.stream == _s._mejoras[nombre] and v.pitch_scale == 1.0 \
			and is_equal_approx(v.volume_db, float(NIVELES_MEJORAS[nombre]))
		_pasar(5.0)
		_comprobar("(mejoras) su método pide «%s» al momento, a su volumen, una vez y nada más" % nombre,
			bien and _oido() == nombre, "%s · %s dB" % [_oido(), v.volume_db])
	var cogidas_mal := PackedStringArray()
	for mejora in ["braseros", "lapidas", "vela", "cuenco", "fuelle", "pabilo", "tres_golpes"]:
		_s.callar_todo()
		_vacio()
		_s.mejora_cogida(mejora)
		if _oido() != "mejora_cogida":
			cogidas_mal.append("%s: «%s»" % [mejora, _oido()])
	_comprobar("(mejoras) coger cualquiera de las siete suena «mejora_cogida»", cogidas_mal.is_empty(), str(cogidas_mal))
	_vacio()
	for nombre in SonidoNoche.SONIDOS_MEJORAS:
		_s.reproducir(nombre)
		_s.golpe_mesa(nombre, nombre)
	_comprobar("(mejoras) por su nombre no suenan: solo por su método", _s.oidos.size() == 0, _oido())

	_mejoras_que_actuan()

	# --- la oferta espera: 1,2 s tras la campanada que la abre
	_s.callar_todo()
	_vacio()
	_s.campanada(10.0)
	_s.oferta_abierta()
	var esperando: String = ",".join(_s.mejoras_esperando())
	var h: Array = _pasar(4.0)
	_comprobar("(mejoras) la oferta suena 1,2 s después de la campanada que la abre, una vez",
		esperando == "oferta_abierta" and h.size() == 1 and h[0][1] == "oferta_abierta" and absf(float(h[0][0]) - 1.2) < 0.03
		and is_equal_approx(_voz_mejora().volume_db, -6.0), "%s · %s" % [esperando, str(h)])
	# …y, si el toque ha cumplido una hora, tras la última de sus campanadas (0,9 × 3 + 1,2).
	_s.callar_todo()
	_vacio()
	_s.oferta_abierta()
	_s.dar_hora(3)
	h = _pasar(7.0)
	_comprobar("(mejoras) con la hora 3, la oferta espera a sus tres campanadas y suena 1,2 s después de la última",
		str(h.map(func(x: Array) -> String: return x[1])) == str(["campanada_mediana", "campanada_mediana", "campanada_mediana", "oferta_abierta"])
		and absf(float(h[3][0]) - 3.9) < 0.05, str(h))
	# Cogida antes de que suene, no suena; y la que se abre detrás (la de la cola), sí.
	_s.callar_todo()
	_vacio()
	_s.oferta_abierta()
	_pasar(0.5)
	_s.mejora_cogida("vela")
	_pasar(4.0)
	var sin_oferta := _oido()
	_vacio()
	_s.oferta_abierta()
	_s.mejora_cogida("vela")
	_s.oferta_abierta()
	_s.oferta_abierta()
	h = _pasar(4.0)
	_comprobar("(mejoras) si se coge antes de que suene la oferta, ya no suena; la que se abre detrás sí, y una sola vez",
		sin_oferta == "mejora_cogida" and _oido() == "mejora_cogida,oferta_abierta" and h.size() == 1, "%s · %s" % [sin_oferta, _oido()])

	# --- la gota: por lo que entró
	var gotas_mal := PackedStringArray()
	for c in [[12.0, "gota_sube", -8.0], [30.0, "gota_sube", -8.0], [6.0, "gota_sube", -11.0], [3.0, "gota_sube", -12.5],
			[0.01, "gota_sube", -13.995], [0.0, "gota_no_cabe", -9.0], [-2.0, "gota_no_cabe", -9.0], [NAN, "gota_no_cabe", -9.0]]:
		_s.callar_todo()
		_vacio()
		_s.gota_de_cera(float(c[0]))
		h = _pasar(3.0)
		if h.size() != 1 or h[0][1] != c[1] or absf(float(h[0][0]) - 0.35) > 0.03 or absf(_voz_mejora().volume_db - float(c[2])) > 0.001:
			gotas_mal.append("%s s: %s a %s dB" % [c[0], str(h), _voz_mejora().volume_db])
	_comprobar("(mejoras) la gota, 0,35 s después: sube con lo que entró (12 s entera, 6 y 3 más floja) y con 0 suena «no cabe»",
		gotas_mal.is_empty(), "; ".join(gotas_mal))

	# --- la cera: una gota por cera, contables, y tras la hora
	var ceras_mal := PackedStringArray()
	for c in [[0, 0], [-1, 0], [1, 1], [3, 3], [6, 6], [20, 6]]:
		_s.callar_todo()
		_vacio()
		_s.cera_ganada(int(c[0]))
		h = _pasar(4.0)
		var bien: bool = h.size() == int(c[1])
		for i in h.size():
			if h[i][1] != "cera_ganada" or absf(float(h[i][0]) - (0.5 + 0.14 * i)) > 0.035:
				bien = false
		if not bien:
			ceras_mal.append("%d: %s" % [c[0], str(h)])
	_comprobar("(mejoras) la cera ganada: una gota por cera, cada 0,14 s, como mucho seis", ceras_mal.is_empty(), "; ".join(ceras_mal))
	_s.callar_todo()
	_vacio()
	_s.dar_hora(2)
	_s.cera_ganada(2)
	_s.oferta_abierta()
	h = _de_mejoras(_pasar(6.0))
	_comprobar("(mejoras) con la hora 2: las campanadas, luego las dos ceras y luego la oferta, sin pisarse",
		h.size() == 3 and h[0][1] == "cera_ganada" and h[1][1] == "cera_ganada" and h[2][1] == "oferta_abierta"
		and absf(float(h[0][0]) - 2.3) < 0.05 and absf(float(h[2][0]) - 3.0) < 0.05, str(h))

	# --- los braseros seguidos: suben hasta el décimo
	_s.callar_todo()
	_vacio()
	_s.brasero_seguido(0)
	_s.brasero_seguido(1)
	_comprobar("(mejoras) el primer brasero no suena a seguido", _s.oidos.size() == 0, _oido())
	var tonos: Array[float] = []
	var seg_mal := PackedStringArray()
	for k in range(2, 14):
		_s._process(0.2)
		_vacio()
		_s.brasero_seguido(k)
		var v := _voz_seguido()
		tonos.append(v.pitch_scale)
		if _oido() != "brasero_seguido" or not is_equal_approx(v.volume_db, -10.0):
			seg_mal.append("%d: «%s» a %s dB" % [k, _oido(), v.volume_db])
	var suben := true
	for i in range(1, 9):
		suben = suben and tonos[i] > tonos[i - 1] * 1.04
	_comprobar("(mejoras) cada brasero seguido suena, uno por golpe y a su volumen", seg_mal.is_empty(), str(seg_mal))
	_comprobar("(mejoras) los braseros suben de tono del segundo (×1,06) al décimo (×1,68), y del décimo no pasan",
		suben and absf(tonos[0] - 1.0595) < 0.001 and absf(tonos[8] - 1.6818) < 0.001
		and tonos[9] == tonos[8] and tonos[11] == tonos[8], str(tonos))
	_s._process(0.2)
	_vacio()
	_s.brasero_seguido(3)
	_s._process(0.05)
	_s.brasero_seguido(4)
	var pronto := _oido()
	_s._process(0.03)
	_s.brasero_seguido(5)
	_comprobar("(mejoras) los braseros seguidos guardan los 70 ms", pronto == "brasero_seguido" and _oido() == "brasero_seguido,brasero_seguido",
		"%s · %s" % [pronto, _oido()])
	_s.cripta = true
	_s.agache_db = -8.0
	_s._process(0.2)
	_s.campanada(10.0)
	_s.brasero_seguido(3)
	var v_agachado: float = _voz_seguido().volume_db
	_s.mejora_cogida("vela")
	_comprobar("(mejoras) con una campanada arrancando, el brasero seguido baja como la mesa y la mejora cogida no",
		is_equal_approx(v_agachado, -18.0) and is_equal_approx(_voz_mejora().volume_db, -4.0), "%s · %s" % [v_agachado, _voz_mejora().volume_db])
	_s.cripta = false

	# --- el volumen: mejoras_db suma, y el techo
	var vol_mal := PackedStringArray()
	for d in [-4.0, 2.0, 12.0]:
		_s.mejoras_db = d
		for nombre in SonidoNoche.SONIDOS_MEJORAS:
			_s.callar_todo()
			_s._sonar_mejora(nombre)
			var v := _voz_seguido() if nombre == "brasero_seguido" else _voz_mejora()
			var quiere: float = minf(float(NIVELES_MEJORAS[nombre]) + float(d), 3.0)
			var pico: float = v.volume_db + float(_medir_wav(nombre)["pico"])
			if not is_equal_approx(v.volume_db, quiere) or pico > 0.01:
				vol_mal.append("%s con %s: %s dB, pico %s" % [nombre, d, v.volume_db, pico])
	_comprobar("(mejoras) mejoras_db (-4, 2 y 12) sube y baja los trece, y ninguno, ni con 12, pasa de 0 dBFS él solo",
		vol_mal.is_empty(), "; ".join(vol_mal))
	_s.mejoras_db = 0.0

	# --- no le quitan la voz a nada de lo de antes
	_s.callar_todo()
	var antes := [_s._sig_campana, _s._sig_vela, _s._sig_ensena, _s._sig_repique, _s._sig_mesa, _s._siguiente]
	_s.campanada(25.0)
	_s.reproducir("alba")
	_s.reproducir("bumper")
	antes = [_s._sig_campana, _s._sig_vela, _s._sig_ensena, _s._sig_repique, _s._sig_mesa, _s._siguiente]
	var sonaban: int = _s.sonando()
	for i in 4:
		_pedir_todas()
		_pasar(0.1)
	_comprobar("(mejoras) no tocan las voces de lo demás (la campanada, el alba y el golpe siguen en las suyas)",
		sonaban == 3 and str(antes) == str([_s._sig_campana, _s._sig_vela, _s._sig_ensena, _s._sig_repique, _s._sig_mesa, _s._siguiente])
		and _s._propios_noche["alba"].playing, "%d · %s" % [sonaban, str(antes)])
	# La rueda busca una voz libre: seis a la vez caben, y la mejora cogida no la corta la gota.
	_s.callar_todo()
	_s.mejora_cogida("vela")
	var vm := _voz_mejora()
	for i in 5:
		_s.fila_de_huesos()
	var seis := 0
	for v: AudioStreamPlayer in _s._rueda_mejoras:
		seis += 1 if v.playing else 0
	_comprobar("(mejoras) caben seis a la vez sin cortar la primera", seis == 6 and vm.stream == _s._mejoras["mejora_cogida"], str(seis))

	# --- mudo, pausa, callar_todo, vela apagada y apagarlas a medias
	_s.callar_todo()
	_vacio()
	_s.mudo = true
	_pedir_todas()
	_comprobar("(mejoras) con mudo (la portada) no suenan ni esperan", _s.oidos.size() == 0 and _s.mejoras_esperando().is_empty(), _oido())
	_s.mudo = false
	_s.pausar(true)
	_pedir_todas()
	_comprobar("(mejoras) en pausa no se piden", _s.oidos.size() == 0 and _s.mejoras_esperando().is_empty(), _oido())
	_s.pausar(false)
	_s.oferta_abierta()
	_pasar(1.0)
	_s.pausar(true)
	_pasar(3.0)
	var en_pausa := _oido()
	_s.pausar(false)
	h = _pasar(1.0)
	_comprobar("(mejoras) la que esperaba se queda quieta en la pausa y al seguir suena con lo que le faltaba (0,2 s)",
		en_pausa == "" and h.size() == 1 and absf(float(h[0][0]) - 0.2) < 0.03, "%s · %s" % [en_pausa, str(h)])
	_s.callar_todo()
	_vacio()
	_pedir_todas()
	_s.callar_todo()
	var tras_callar: int = _s.sonando()
	_vacio()
	_pasar(4.0)
	_comprobar("(mejoras) callar_todo las para y se lleva las que esperaban", tras_callar == 0 and _s.oidos.size() == 0, "%d · %s" % [tras_callar, _oido()])
	_vacio()
	_s.oferta_abierta()
	_s.gota_de_cera(12.0)
	_s.gota_de_cera(0.0)
	_s.cera_ganada(2)
	_s.callar_campanadas()
	var n_esperan: int = _s.mejoras_esperando().size()
	_s.callar_chorro()
	_pasar(4.0)
	_comprobar("(mejoras) al apagarse la vela, la oferta y la gota que esperaban no suenan; la cera ganada, sí",
		n_esperan == 5 and _oido() == "cera_ganada,cera_ganada", "%d · %s" % [n_esperan, _oido()])
	_vacio()
	_s.oferta_abierta()
	_s.mejoras_suena = false
	_pasar(4.0)
	_comprobar("(mejoras) apagarlas con una esperando: no suena", _s.oidos.size() == 0 and _s.mejoras_esperando().is_empty(), _oido())
	_s.callar_todo()
	_pedir_todas()
	_comprobar("(mejoras) vueltas a apagar, los diez métodos no hacen nada",
		_s.oidos.size() == 0 and _s.mejoras_esperando().is_empty() and _s.sonando() == 0, _oido())
	await _como_el_7dic("mejoras vueltas a false")

## `mejora_actua`: qué suena con cada mejora de las que actúan, y qué no.
func _mejoras_que_actuan() -> void:
	var mal := PackedStringArray()
	for c in [["cuenco", 0.0, true, "cuenco_lleno"], ["cuenco", 7.0, false, "cuenco_gastado"], ["cuenco", 0.0, false, "cuenco_gastado"],
			["fuelle", 0.4, false, "fuelle_sopla"], ["pabilo", 0.0, false, "pabilo_guarda"], ["tres_golpes", 9.0, false, "tercera_campanada"],
			["braseros", 4.0, false, ""], ["lapidas", 4.0, false, ""], ["vela", 12.0, false, ""], ["", 1.0, false, ""], ["otra", 1.0, false, ""]]:
		_s.callar_todo()
		_vacio()
		_s.mejora_actua(String(c[0]), float(c[1]), bool(c[2]))
		_pasar(2.0)
		if _oido() != String(c[3]):
			mal.append("%s (cuenco lleno: %s): «%s»" % [c[0], c[2], _oido()])
	_comprobar("(mejoras) cuando una actúa suena lo suyo (cuenco, fuelle, pabilo, tres golpes); braseros, lápidas y vela no suenan dos veces",
		mal.is_empty(), "; ".join(mal))
	# La tercera campanada: encima de su campanada; con una hora o con el alba, no.
	_s.callar_todo()
	_vacio()
	_s.campanada(5.0)
	_s.mejora_actua("tres_golpes", 9.0)
	var h: Array = _pasar(3.0)
	_comprobar("(mejoras) los tres golpes suenan encima de su campanada (en menos de 0,1 s), una vez",
		h.size() == 1 and h[0][1] == "tercera_campanada" and float(h[0][0]) < 0.1, str(h))
	_s.callar_todo()
	_vacio()
	_s.mejora_actua("tres_golpes", 9.0)
	_s.dar_hora(2)
	h = _pasar(5.0)
	_comprobar("(mejoras) si el toque de la tercera cumple una hora, suenan las campanadas de la hora y los tres golpes no",
		str(h.map(func(x: Array) -> String: return x[1])) == str(["campanada_mediana", "campanada_mediana"]), str(h))
	_s.callar_todo()
	_vacio()
	_s.mejora_actua("tres_golpes", 9.0)
	_s.reproducir("alba")
	_pasar(1.0)
	_comprobar("(mejoras) si el toque de la tercera trae el alba, los tres golpes no suenan", _oido() == "alba", _oido())
	# Con la vela ya apagada (la escena llama a `callar_chorro`) no suena ninguna: la bola que
	# acaba la noche gasta el cuenco, y ya no hay noche que salvar. Otra noche empieza con
	# `callar_todo`, y vuelven.
	_s.callar_todo()
	_s.callar_campanadas()
	_s.callar_chorro()
	_vacio()
	for mejora in ["cuenco", "fuelle", "pabilo", "tres_golpes"]:
		_s.mejora_actua(mejora, 9.0, false)
	_pasar(2.0)
	var apagada := _oido()
	_s.callar_todo()
	_vacio()
	_s.mejora_actua("cuenco", 9.0, false)
	_comprobar("(mejoras) con la vela apagada no suena ninguna de las que actúan, y a la noche siguiente sí",
		apagada == "" and _oido() == "cuenco_gastado", "%s · %s" % [apagada, _oido()])
	# Los soplos: dos raíles pegados, uno solo; pasado el hueco, otra vez. Cada uno con su cuenta.
	_s.callar_todo()
	_s._process(1.0)
	_vacio()
	_s.mejora_actua("pabilo", 0.0)
	_s._process(0.5)
	_s.mejora_actua("pabilo", 0.0)
	_s.mejora_actua("fuelle", 0.4)
	var pronto := _oido()
	_s._process(0.15)
	_s.mejora_actua("pabilo", 0.0)
	_comprobar("(mejoras) el soplo del pabilo no se repite antes de 0,6 s, y no calla al del fuelle",
		pronto == "pabilo_guarda,fuelle_sopla" and _oido() == "pabilo_guarda,fuelle_sopla,pabilo_guarda", "%s · %s" % [pronto, _oido()])
	_s.callar_todo()
	_s.mudo = true
	_s.mejora_actua("pabilo", 0.0)
	_s.mudo = false
	_vacio()
	_s.mejora_actua("pabilo", 0.0)
	_comprobar("(mejoras) uno que no sonó por estar mudo no gasta el hueco del siguiente", _oido() == "pabilo_guarda", _oido())

## Lo que hay de verdad en el wav `nombre` (el de `sonido/`, no la copia importada): el pico y la
## media (dBFS), cuántos segundos suena (tramos de 10 ms por encima de -40 dBFS) y las muestras
## primera y última.
var _medidos: Dictionary = {}

func _medir_wav(nombre: String) -> Dictionary:
	if _medidos.has(nombre):
		return _medidos[nombre]
	var b := FileAccess.get_file_as_bytes("res://cripta3d/una_noche/sonido/%s.wav" % nombre)
	# La cabecera que escribe `sonidos_cripta.py` son 44 bytes; detrás, las muestras de 16 bits.
	var n := (b.size() - 44) / 2
	if n <= 0:
		return {"pico": -99.0, "media": -99.0, "suena": 0.0, "primera": 1, "ultima": 1}
	var pico := 0
	var suma := 0.0
	var tramos := 0
	var tope := 0
	for i in n:
		var x := absi(b.decode_s16(44 + i * 2))
		pico = maxi(pico, x)
		tope = maxi(tope, x)
		suma += float(x) * float(x)
		if i % 441 == 440:
			tramos += 1 if tope > 328 else 0
			tope = 0
	var m := {"pico": linear_to_db(pico / 32768.0), "media": linear_to_db(sqrt(suma / n) / 32768.0),
		"suena": tramos * 0.01, "primera": b.decode_s16(44), "ultima": b.decode_s16(44 + (n - 1) * 2)}
	_medidos[nombre] = m
	return m
