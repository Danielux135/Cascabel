extends "res://cripta3d/cripta_3d.gd"

## LA PRUEBA DE CRIPTA. Es la escena de siempre (`cripta_3d.gd`, de la que
## hereda sin tocarla) con tres cosas que jugar encima y una grabadora debajo.
##
##   A MI AIRE                 20 minutos de la mesa de hoy, como juegue cada uno.
##   APUNTAR CONTRA APORREAR   6 tramos de 5 minutos, alternando: jugando lo mejor
##                             que se sepa, y dándole a las palas sin mirar.
##   LA NOCHE                  el boceto del juego nuevo de `RUMBO.md`: repique,
##                             campana, vela, horas y alba (`noche.gd`).
##
## El juego APUNTA SOLO lo que pasa (`telemetria.gd`), en un fichero por sesión
## fuera del repo, y `cripta3d/herramientas/resultados.py` saca de ahí la hoja
## que dice qué ha salido. Para qué sirve cada cosa está en `prueba/LEEME.md`.
##
##     Godot --path <repo> res://cripta3d/prueba/prueba.tscn
##
## TECLAS, además de las de la mesa (A / D palas, ESPACIO lanzar, C cámara)
##   en los carteles   la tecla que diga cada opción · ENTER seguir · ESC volver
##   jugando un tramo  B «no veo la bola» · P pausa · ESC dejarlo
##   Durante un tramo NO van R (bola nueva), M (bola extra), T (jugador
##   automático) ni 1 / 2 / 3 (criaturas): se mide la mesa sola y con las manos.
##
## OPCIONES (detrás de `--`), además de las de `cripta_3d.gd`
##   --registro=<carpeta>   dónde se guardan los ficheros (por defecto, la
##                          carpeta hermana del repo, `../cascabel-prueba`)
##   --min-aire=20          minutos de A MI AIRE
##   --min-tramo=5          minutos de cada tramo de APUNTAR CONTRA APORREAR
##   --tramos=6             cuántos tramos (pares: mitad y mitad)
##   --empieza=apuntar      con qué empieza: apuntar o aporrear. Sin decirlo,
##                          alterna de una sesión a la siguiente de esa persona
##   --k=1.2                cuánto más cuesta cada hora de LA NOCHE que la anterior
##   --nombres=DANIEL,FÁTIMA
##   --persona=FÁTIMA       entra directamente a elegir qué se juega
##   --auto=aire:2,duelo:1,noche:2   SIN MANOS, para probar esto: juega el
##                          jugador automático una sesión de A MI AIRE de 2 min,
##                          otra de tramos de 1 min y 2 noches, saltándose los
##                          carteles. Los ficheros salen marcados `automatico=1`.
##   --auto-espera=0.4      sin manos, segundos que se queda cada cartel (para
##                          que a una captura le dé tiempo a verlo)
##
## CÓMO ESTÁ HECHO. La mesa es `mesa_prueba.gd`, que con `campana_nueva` apagada
## es la de CRIPTA coma por coma. En A MI AIRE y en los tramos la campana que se
## ve y suena es LA DE HOY, y las reglas nuevas se llevan por dentro («en
## sombra») solo para poder decir cuánto habría bajado de la campana. En LA
## NOCHE mandan las reglas nuevas: la mesa se aparta de la campana y esta escena
## le escribe lo que `noche.gd` decide, para que el mundo y el marcador la
## pinten igual que siempre.

const MesaPrueba := preload("res://cripta3d/prueba/mesa_prueba.gd")
const Noche := preload("res://cripta3d/prueba/noche.gd")
const Telemetria := preload("res://cripta3d/prueba/telemetria.gd")
const PantallaPrueba := preload("res://cripta3d/prueba/pantalla_prueba.gd")

enum Estado { QUIEN, QUE, ANTES, JUGANDO, PAUSA, DESCANSO, FIN, LIBRE }

## Cada cuánto se vuelca el fichero a disco, se apunta el reloj de pared y, en la
## noche, cómo va la vela (s de juego).
const CADA_VOLCADO := 1.0
const CADA_RELOJ := 10.0
const CADA_VELA := 5.0
## Un palazo cuenta como «tiro desde la cuna» si llega este rato después de que
## la bola deje de estar parada en esa pala.
const VENTANA_TIRO_CUNA := 1.5
## Lo que carga el saque que da el juego solo: lo mismo que el jugador automático.
const SAQUE_CARGA := 1.0
const SAQUE_ESPERA := 1.2
## Cada cuánto se apunta dónde está la bola («pos»), en s de juego.
const CADA_POS := 0.25

## LO QUE DICE LA CAMPANA EN LA NOCHE. El marcador de la mesa libre dice «TODO
## VALE DOBLE» y «UNA RAMPA LA ARMA», y en la noche no hay puntos que doblar: la
## campana, al tocar, baja el repique a la vela, y la arman solo los cuatro
## raíles que pagan. Un rótulo que explica la regla de otro modo de juego es
## peor que no tener rótulo. Caben en el ancho del bloque de la campana (unas 26
## letras): «GALERÍA, TOBOGÁN, CORO O CATACUMBA» se salía 35 px por la derecha.
const PIES_NOCHE := {"carga": "SE CARGA EN LOS RAÍLES", "toca": "EL REPIQUE BAJA A LA VELA",
	"armada": "COMPLETA UN RAÍL Y TOCA", "llena": "UN RAÍL LA ARMA"}
## Las teclas que la ayuda (H) enseña MIENTRAS SE MIDE: solo las que hacen algo.
## Las de la mesa libre (bola extra, bola nueva, piloto, criaturas) aquí no
## pasan, y enseñarlas era invitar a pulsar teclas muertas.
const TECLAS_PRUEBA := [["A / D", "PALAS"], ["ESPACIO", "LANZAR (MANTENER)"],
	["C", "CAMBIAR DE CÁMARA"], ["B", "NO VEO LA BOLA"], ["P", "PAUSA"],
	["G", "CALIDAD DE LOS GRÁFICOS"], ["H", "CERRAR LA AYUDA"]]

## POR QUÉ LADO SE PIERDE LA BOLA. No se mira dónde drena, sino por dónde cruzó
## BAJANDO esta altura la última vez: por debajo de ella no hay pared entre el
## outlane izquierdo y el hueco de debajo de la pala, y una de cada cinco bolas
## del outlane acababa apuntada como «centro». Los dos cortes son las paredes de
## los inlanes a esa altura. Son de la mesa de CRIPTA: una escena que herede con
## otra mesa los cambia en su `_ready`, antes de `super._ready()`.
var pie_y := 1170.0
var pie_izq := 87.0
var pie_der := 308.0

var _estado := Estado.QUIEN
var _persona := ""
## "aire" | "duelo" | "noche" | "libre": lo que se ha elegido jugar.
var _sesion := ""
var _tramos: Array[Dictionary] = []
var _i_tramo := 0
## El tramo en curso: {"clave": "apuntar1", "modo": "apuntar", "segundos": 300.0}
var _tramo: Dictionary = {}
## Lo que ya se ha jugado en esta sesión, para los carteles de descanso y de fin.
var _hechos: Array[Dictionary] = []
## Segundos de juego de la sesión: no corre en los carteles ni en pausa.
var _reloj := 0.0
var _t_tramo := 0.0
var _sello := ""
var _pared0 := 0
## Lo que va en la cabecera del fichero: los números con los que se juega.
var _cabecera: Dictionary = {}

var _grab: Telemetria = Telemetria.new()
var _noche: Noche = Noche.new()
var _vista: PantallaPrueba = null
var _mesa_p: MesaPrueba = null

# --- lo que se va mirando dentro de un tramo
var _t_volcado := 0.0
var _t_pared := 0.0
var _t_vela := 0.0
var _t_saque := 0.0
var _en_cuna := false
var _lado_en_cuna := 0
var _lado_cuna := 0
var _t_fin_cuna := -99.0
var _toques_hoy := 0
var _avisado_poca := false
var _ultimo_pitido := 0
## La hora que se acaba de cumplir en el toque en curso (0 si ninguna), y si ha
## sido el alba: para que el aviso del toque lo diga.
var _hora_recien := 0
var _alba_recien := false
var _t_pos := 0.0
## La x del último cruce hacia abajo de `pie_y` de la bola en juego; -1 si no ha
## cruzado desde que se sirvió.
var _x_pie := -1.0
## Lo que la mesa cuenta mientras se mueve, a la espera de escribirse en su orden.
var _reteniendo := false
var _retenidos: Array[Array] = []

# --- opciones de arranque
var _dir_registro := ""
var _min_aire := 20.0
var _min_tramo := 5.0
var _n_tramos := 6
var _empieza := ""
var _k := 1.2
var _nombres: Array[String] = ["DANIEL", "FÁTIMA"]
## Sin manos: la cola de sesiones que juega sola. Cada una, {"modo", "valor"}.
var _auto: Array[Dictionary] = []
var _automatico := false
## Sin manos, lo que se queda cada cartel en pantalla antes de seguir solo (s).
var _auto_cartel := 0.4
var _auto_espera := 0.0
var _noches_auto := 0

func _nueva_mesa() -> MesaCripta:
	return MesaPrueba.new()

## Qué mesa se juega, para la cabecera del fichero («# mesa=»). Una escena que
## herede de esta con otra mesa devuelve aquí su nombre («grande»).
func _nombre_mesa() -> String:
	return "cripta"

## El nombre con que la hoja enseña una pieza, o "" para el de siempre (BRASEROS,
## LÁPIDAS, SARCÓFAGO…). Una escena con otra mesa lo sobrescribe para que sus
## piezas nuevas salgan aparte de las viejas. `i` es el número de la pieza dentro
## de su tipo (en las dianas, su banco) y `donde`, su sitio en px de mesa.
func _rotulo_de_pieza(_tipo: String, _i: int, _donde: Vector2) -> String:
	return ""

## Las zonas de la mesa, una por elemento: «nombre;x0;y0;x1;y1» en px de mesa.
## Con ellas la hoja cuenta el tiempo de la bola por zona; sin ellas (la mesa de
## siempre) lo parte en tercios.
func _zonas_de_mesa() -> PackedStringArray:
	return PackedStringArray()

## El nombre de la mesa que se LEE: en el cartel de inicio y en el título de la
## ventana. Una escena con otra mesa pone aquí el suyo.
func _titulo_mesa() -> String:
	return "CRIPTA"

## Lo que dice la opción 4 del cartel «¿QUÉ JUGAMOS?».
func _texto_mesa_libre() -> String:
	return "MESA LIBRE — CRIPTA como siempre, con sus criaturas. No se apunta nada."

## El nombre de la cámara puesta, para apuntar «no veo la bola». Una escena con
## una cámara más (la del ÁBSIDE de la mesa grande) dice aquí la suya.
func _nombre_de_camara() -> String:
	return VISTAS[vista]

## En MESA LIBRE todas las teclas pasan a la escena de siempre. Una escena con una
## tecla propia (la C de la vista del ÁBSIDE) se la queda aquí devolviendo `true`.
func _tecla_de_mesa_libre(_k: Key) -> bool:
	return false

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--registro="):
			_dir_registro = arg.trim_prefix("--registro=")
		elif arg.begins_with("--min-aire="):
			_min_aire = maxf(float(arg.trim_prefix("--min-aire=")), 0.05)
		elif arg.begins_with("--min-tramo="):
			_min_tramo = maxf(float(arg.trim_prefix("--min-tramo=")), 0.05)
		elif arg.begins_with("--tramos="):
			_n_tramos = maxi(int(arg.trim_prefix("--tramos=")), 2)
		elif arg.begins_with("--empieza="):
			_empieza = arg.trim_prefix("--empieza=")
		elif arg.begins_with("--k="):
			_k = maxf(float(arg.trim_prefix("--k=")), 1.0)
		elif arg.begins_with("--nombres="):
			var lista := arg.trim_prefix("--nombres=").split(",", false)
			if lista.size() >= 2:
				_nombres = [lista[0].to_upper(), lista[1].to_upper()]
		elif arg.begins_with("--persona="):
			_persona = arg.trim_prefix("--persona=").to_upper()
		elif arg.begins_with("--auto-espera="):
			_auto_cartel = maxf(float(arg.trim_prefix("--auto-espera=")), 0.05)
		elif arg.begins_with("--auto="):
			for trozo in arg.trim_prefix("--auto=").split(",", false):
				var par := trozo.split(":")
				if par.size() == 2 and par[0] in ["aire", "duelo", "noche"]:
					_auto.append({"modo": par[0], "valor": maxf(float(par[1]), 0.05)})
	if _dir_registro == "":
		_dir_registro = Telemetria.carpeta_por_defecto()
	_automatico = not _auto.is_empty()

	super._ready()
	get_window().title = "Cascabel 3D · %s · la prueba" % _titulo_mesa()
	_mesa_p = mesa as MesaPrueba
	_conectar_prueba()

	var capa := CanvasLayer.new()
	capa.layer = 2
	add_child(capa)
	_vista = PantallaPrueba.new()
	_vista.set_anchors_preset(Control.PRESET_FULL_RECT)
	capa.add_child(_vista)

	if _automatico:
		_persona = "AUTOMATICO"
		_siguiente_auto()
	elif _persona != "":
		_ir_a_que()
	else:
		_ir_a_quien()

# ------------------------------------------------------------------- lo que se oye

## Lo que la mesa cuenta, hacia la grabadora y hacia las reglas nuevas. Va
## DESPUÉS de `super._ready()`, así que en cada suceso primero habla la escena
## de siempre (sus puntos, sus avisos) y después esto: un aviso de aquí pisa al
## de allí, que es lo que se quiere en LA NOCHE.
func _conectar_prueba() -> void:
	# Cada golpe lleva DÓNDE ha sido, para que la hoja sepa a qué pieza y a qué
	# zona de la mesa se lo apunta (en una mesa con seis bumpers, cuáles trabajan).
	mesa.bumper_golpeado.connect(func(q: Vector2, _f: float) -> void: _golpe("bumper", "", q))
	mesa.slingshot_golpeado.connect(func(q: Vector2, _f: float) -> void: _golpe("sling", "", q))
	mesa.poste_golpeado.connect(func(q: Vector2, _f: float) -> void:
		_apunta("poste", int(round(q.x)), int(round(q.y))))
	mesa.target_abatido.connect(func(q: Vector2, banco: int) -> void: _golpe("diana", banco, q))
	mesa.banco_completado.connect(func(_p: Vector2, banco: int) -> void: _golpe("banco", banco))
	mesa.girador_girado.connect(func(_p: Vector2, i: int, _f: float) -> void: _golpe("torno", i))
	mesa.platillo_capturado.connect(func(_p: Vector2, i: int) -> void: _golpe("sarcofago", i))
	mesa.platillo_expulsado.connect(func(_p: Vector2, i: int) -> void: _apunta("plat_out", i))
	_mesa_p.rail_entrado.connect(_al_entrar)
	mesa.rampa_salida.connect(_al_salir)
	mesa.rampa_fallada.connect(func(_p: Vector2, i: int, _r: float) -> void: _al_fallar(i, "r_fail"))
	mesa.rampa_devuelta.connect(func(_p: Vector2, i: int) -> void: _al_fallar(i, "r_dev"))
	mesa.carga_cambiada.connect(func(f: float, armada: bool) -> void:
		_apunta("carga", f, 1 if armada else 0))
	mesa.descarga_empezada.connect(func(_p: Vector2, _s: float) -> void:
		_toques_hoy += 1
		_apunta("toca"))
	mesa.descarga_terminada.connect(func() -> void: _apunta("toca_fin"))
	mesa.bola_cayo.connect(func(_p: Vector2, d: int, h: int) -> void: _apunta("caida", d, h))
	mesa.busqueda_bola.connect(func(_p: Vector2) -> void: _apunta("busqueda"))
	mesa.flipper_golpeado.connect(func(q: Vector2, f: float) -> void:
		_apunta("toque", snappedf(f, 1.0), int(round(q.x)), int(round(q.y))))
	mesa.atrape_cambiado.connect(_al_atrapar)
	mesa.bola_drenada.connect(_al_perder)

	_noche.campana_cambiada.connect(func(_c: float, _ll: bool, _a: bool) -> void: _reflejar_campana())
	_noche.campana_tocada.connect(_al_tocar)
	_noche.derramado.connect(func(perdido: float) -> void: _apunta("n_derrama", snappedf(perdido, 0.1)))
	_noche.vela_encendida.connect(func() -> void:
		if _es_noche():
			_apunta("n_luz")
			_avisar("LA VELA SE ENCIENDE", ORO))
	_noche.vela_golpe.connect(func(cambio: float) -> void:
		if _es_noche() and cambio < 0.0:
			_vista.destello("−%d s" % int(round(-cambio)), ALERTA))
	# La hora y el alba se cumplen DENTRO de un toque, y el aviso del toque llega
	# después: aquí se apunta y se hace saltar el rótulo, y el aviso lo escribe
	# `_al_tocar`, que es el último y el que se queda.
	_noche.hora_cumplida.connect(func(numero: int) -> void:
		if not _es_noche():
			return
		_apunta("n_hora", numero)
		_hora_recien = numero
		sonido.reproducir("combo")
		if numero != _noche.horas_alba:
			_vista.destello("HORA %d CUMPLIDA" % numero, ORO))
	_noche.amanece.connect(func() -> void:
		if not _es_noche():
			return
		_apunta("n_alba")
		_alba_recien = true
		sonido.reproducir("salvaguarda")
		_vista.destello("ALBA", ORO))

func _jugando() -> bool:
	return _estado == Estado.JUGANDO

func _es_noche() -> bool:
	return _estado == Estado.JUGANDO and str(_tramo.get("modo", "")) == "noche"

## El marcador enseña la noche jugándola, en su pausa y en su cartel de fin.
func _pinta_noche() -> bool:
	return _sesion == "noche" and str(_tramo.get("modo", "")) == "noche" \
		and _estado in [Estado.JUGANDO, Estado.PAUSA, Estado.FIN]

## Un renglón en el fichero, si se está jugando un tramo.
func _apunta(tipo: String, a: Variant = "", b: Variant = "", c: Variant = "") -> void:
	if not _jugando() or not _grab.abierta():
		return
	var suena := mesa.descarga_restante > 0.0
	if _reteniendo:
		_retenidos.append([tipo, a, b, c, suena])
		return
	_grab.apuntar(_reloj, str(_tramo["clave"]), tipo, a, b, c, suena)

func _golpe(tipo: String, dato: Variant, donde: Vector2 = Vector2.INF) -> void:
	if not _jugando():
		return
	var suceso := "plat_in" if tipo == "sarcofago" else tipo
	if donde == Vector2.INF:
		_apunta(suceso, dato)
	elif str(dato) == "":
		# Sin dato propio (bumper, goma): el sitio va en a y b.
		_apunta(suceso, int(round(donde.x)), int(round(donde.y)))
	else:
		# Con dato propio (la diana lleva su banco): el sitio va en b y c.
		_apunta(suceso, dato, int(round(donde.x)), int(round(donde.y)))
	var suma := _noche.golpe(tipo)
	if tipo == "sarcofago" and _es_noche():
		# La escena de siempre acaba de avisar «+5000», y en la noche cada visita
		# vale la mitad que la anterior hasta el próximo toque: se dice lo que suma.
		_avisar("SARCÓFAGO +%s%s" % [_miles(suma), "" if suma >= 4999.0
			else " · CADA VISITA VALE LA MITAD HASTA EL PRÓXIMO TOQUE"], ORO)

func _al_entrar(indice: int, ratio2: float) -> void:
	if not _jugando() or indice < 0:
		return
	var r := mesa.rampas[indice]
	var escape := r.velocidad_escape if r.velocidad_escape > 0.0 else mesa.p.carga_escape_llano
	# El cociente va como texto con seis decimales: la grabadora recorta los
	# números a cuatro, y con eso la cuenta de la campana se rehace peor.
	_apunta("r_in", r.nombre, snappedf(sqrt(ratio2) * escape, 1.0), "%.6f" % ratio2)
	_noche.entra_rail(r.nombre, ratio2)

func _al_salir(_punto: Vector2, indice: int) -> void:
	if not _jugando():
		return
	var nombre := mesa.rampas[indice].nombre
	_apunta("r_out", nombre)
	var estaba := _noche.armada
	_noche.completa_rail(nombre)
	if _noche.armada and not estaba:
		_apunta("n_arma", nombre)
		if _es_noche():
			# La escena de siempre dice «completa un recorrido», y aquí no vale
			# cualquiera: la ESCALERA no la toca.
			_avisar("CAMPANA ARMADA · TÓCALA CON GALERÍA, TOBOGÁN, CORO O CATACUMBA", ORO)
	if _es_noche():
		# El ocho de la mesa de hoy (encadenar recorridos sube el multiplicador) no
		# es de la noche: se apaga para que ningún aviso lo enseñe.
		multiplicador = 1
		_combo = 0.0

func _al_fallar(indice: int, tipo: String) -> void:
	if not _jugando():
		return
	var nombre := mesa.rampas[indice].nombre
	_apunta(tipo, nombre)
	_noche.falla_rail(nombre)
	if _es_noche() and _noche.estado_campana() == "LLENA":
		_avisar("NO LLEGA · LA CAMPANA SIGUE LLENA · COMPLETA UN RAÍL", TENUE)

func _al_perder() -> void:
	if not _jugando():
		return
	# El lado, por el último cruce bajando de `pie_y`; si no lo hubo, por donde
	# drenó, con los cortes de antes.
	var lado := ""
	if _x_pie >= 0.0:
		lado = "izq" if _x_pie < pie_izq else ("der" if _x_pie > pie_der else "centro")
	else:
		var x: float = mesa.bolas[0].pos.x
		lado = "izq" if x < 110.0 else ("der" if x > 290.0 else "centro")
	_x_pie = -1.0
	_apunta("drena", lado)
	if _en_cuna:
		_en_cuna = false
		_apunta("cuna", 0)
	var derrama := _noche.repique > 0.0
	_noche.drena()
	if _es_noche() and not _noche.terminada:
		if _noche.encendida:
			_avisar("BOLA PERDIDA · −%d s%s" % [int(round(_noche.vela_por_drenaje)),
				" · SE DERRAMA MEDIA CAMPANA" if derrama else ""], ALERTA)
		elif derrama:
			_avisar("BOLA PERDIDA · SE DERRAMA MEDIA CAMPANA", ALERTA)

func _al_atrapar(atrapada: bool) -> void:
	if not _jugando() or atrapada == _en_cuna:
		return
	_en_cuna = atrapada
	if atrapada:
		var i := mesa.flippers.find(mesa.flipper_atrapando)
		_lado_en_cuna = mesa.lado_pala[i] if i >= 0 else 0
	else:
		_lado_cuna = _lado_en_cuna
		_t_fin_cuna = _reloj
	_apunta("cuna", 1 if atrapada else 0)

# ------------------------------------------------------------ la campana nueva

## En LA NOCHE la mesa no lleva la campana: se le escribe lo que dicen las
## reglas nuevas, y se avisa como avisaría ella, para que la campana del mundo
## se ladee, se arme y voltee y el marcador la pinte.
func _reflejar_campana() -> void:
	if not _es_noche():
		return
	var cambia := not is_equal_approx(mesa.carga, _noche.carga) \
		or mesa.descarga_armada != _noche.armada
	mesa.carga = _noche.carga
	mesa.descarga_armada = _noche.armada
	if cambia:
		mesa.carga_cambiada.emit(mesa.carga, mesa.descarga_armada)

func _al_tocar(rail: String, soltado: float, segundos: float) -> void:
	if not _jugando():
		return
	_apunta("n_toca", rail, snappedf(soltado, 0.1), snappedf(segundos, 0.01))
	if not _es_noche():
		return
	_reflejar_campana()
	mesa.descarga_restante = _noche.sonando_tiempo
	mesa.descarga_empezada.emit(mesa.bola_en_peligro().pos, mesa.descarga_restante)
	# El aviso de «todo vale doble» de la mesa de hoy no es verdad esta noche.
	_campana_recien = false
	_vista.destello("+%d s" % int(round(segundos)), ORO)
	var texto := "TOCA LA CAMPANA · %s DE REPIQUE · +%d s" % [_miles(soltado),
		int(round(segundos))]
	if _alba_recien:
		texto = "ALBA · HAS GANADO · LA NOCHE SIGUE HASTA QUE LA VELA SE APAGUE"
	elif _hora_recien > 0:
		texto = "HORA %d CUMPLIDA · +%d s · LA SIGUIENTE CUESTA MÁS" % [_hora_recien,
			int(round(segundos))]
	elif _noche.vela >= _noche.vela_tope - 0.01:
		# La vela no pasa de su tope: lo que no cabe no se pierde del todo, que las
		# ánimas de la hora sí cuentan enteras.
		texto += " · VELA LLENA"
	_hora_recien = 0
	_alba_recien = false
	_avisar(texto, ORO)

# --------------------------------------------------------------------- el reloj

func _bola_en_saque() -> bool:
	var b := mesa.bolas[0]
	if not b.viva or b.en_carril:
		return true
	return b.rampa >= 0 and mesa.rampas[b.rampa].nombre == "lanzadera"

## Dónde está una bola, para «pos»: «r» dentro de un raíl, «p» dentro de un
## platillo, «s» en el carril de saque, «a» libre en la cubierta alta y «t»
## libre en el tablero.
func _donde_esta(b: Bola) -> String:
	if b.rampa >= 0:
		return "r"
	if b.platillo >= 0:
		return "p"
	if b.en_carril:
		return "s"
	if b.capa == Colisionador.CAPA_ALTA:
		return "a"
	return "t"

## El saque que da el juego solo, en los tramos: carga un segundo y suelta, lo
## mismo que el jugador automático. Así en APUNTAR y en APORREAR la bola sale
## igual, y la única diferencia entre los dos son las palas.
func _decidir_saque(delta: float, pulsado: bool) -> bool:
	if not _jugando() or not bool(_tramo.get("saque_solo", false)):
		return pulsado
	# Con el jugador automático puesto saca él, que lo hace igual. Dos relojes de
	# saque a la vez, si se desfasan, se tapan los huecos el uno al otro y el
	# lanzador no se suelta nunca (pasó: un tramo entero con la bola en el carril).
	if piloto:
		return false
	# Y aquí la barra no cuenta: quien aporrea sin mirar puede tenerla pisada.
	var en_carril := false
	for b in mesa.bolas:
		if b.viva and b.en_carril and b.libre():
			en_carril = true
	if not en_carril:
		_t_saque = 0.0
		return false
	_t_saque += delta
	var lanzar := _t_saque < SAQUE_CARGA
	if _t_saque > SAQUE_ESPERA:
		_t_saque = 0.0
	return lanzar

func _physics_process(delta: float) -> void:
	if _cargando:
		super._physics_process(delta)
		return
	match _estado:
		Estado.QUIEN, Estado.QUE, Estado.LIBRE:
			# La mesa corre: detrás de los carteles de inicio juega sola, y en
			# MESA LIBRE es la de siempre.
			super._physics_process(delta)
			return
		Estado.JUGANDO:
			pass
		_:
			# Un cartel con la mesa parada. El reloj de la escena sigue, que es
			# con el que se hacen las capturas.
			_tiempo += delta
			if _automatico:
				_auto_espera += delta
				if _auto_espera > _auto_cartel:
					_auto_espera = 0.0
					_seguir()
			return

	_reloj += delta
	_t_tramo += delta
	var servia := _pide_bola
	var cargaba := mesa.cargando
	var fuerza := mesa.carga_lanzador
	var izq0 := _izq_antes
	var der0 := _der_antes
	# Un «lanza» es soltar el lanzador con una bola esperando en el carril, libre,
	# ANTES de mover la mesa. Sin esto se apuntaban también las recargas que el
	# saque solo suelta con la bola ya dentro del CAMPANARIO.
	var con_bola_en_carril := false
	for b in mesa.bolas:
		if b.viva and b.en_carril and b.libre():
			con_bola_en_carril = true
	var b0 := mesa.bolas[0]
	var y_antes: float = b0.pos.y if b0.viva else INF

	# Lo que la mesa cuente dentro de este tic se retiene y se escribe DETRÁS de
	# lo que lo causa: en un mismo instante van primero el saque, las palas y el
	# lanzamiento (que se deciden antes de mover la mesa) y después lo que hizo la
	# bola. Sin esto un palazo saldría apuntado detrás del golpe que da.
	_reteniendo = true
	super._physics_process(delta)
	_reteniendo = false

	if servia:
		_x_pie = -1.0
		_apunta("saque")
		_noche.saque()
	else:
		# El cruce del pie: bola libre en el campo que pasa de estar por encima a
		# estar por debajo. Con la bola recién servida no cuenta (está en el carril).
		b0 = mesa.bolas[0]
		if b0.viva and b0.libre() and not b0.en_carril \
				and y_antes < pie_y and b0.pos.y >= pie_y:
			_x_pie = b0.pos.x
	var quien := "p" if piloto else "h"
	if _izq_antes != izq0:
		_apunta("pala", "izq", 1 if _izq_antes else 0, quien)
		if _izq_antes:
			_mirar_tiro_cuna(-1)
	if _der_antes != der0:
		_apunta("pala", "der", 1 if _der_antes else 0, quien)
		if _der_antes:
			_mirar_tiro_cuna(1)
	if cargaba and not mesa.cargando and con_bola_en_carril:
		_apunta("lanza", snappedf(fuerza, 0.001))
	if not _retenidos.is_empty():
		var clave := str(_tramo["clave"])
		for r: Array in _retenidos:
			_grab.apuntar(_reloj, clave, str(r[0]), r[1], r[2], r[3], bool(r[4]))
		_retenidos.clear()
	# Dónde está la bola, cada cuarto de segundo de juego (la más baja de las vivas).
	_t_pos += delta
	if _t_pos >= CADA_POS - 1.0e-6:
		_t_pos -= CADA_POS
		var bp := mesa.bola_en_peligro()
		if bp.viva:
			_apunta("pos", int(round(bp.pos.x)), int(round(bp.pos.y)), _donde_esta(bp))
	# «En el saque» se mira DESPUÉS de mover la mesa y antes de mover la noche,
	# igual que en `sonda_noche.gd`: así las dos cuentan lo mismo.
	_noche.poner_en_saque(_bola_en_saque())
	_noche.avanzar(delta)

	_t_volcado += delta
	if _t_volcado >= CADA_VOLCADO:
		_t_volcado = 0.0
		_grab.volcar()
	_t_pared += delta
	if _t_pared >= CADA_RELOJ:
		_t_pared = 0.0
		_apunta("reloj", Time.get_ticks_msec() - _pared0)
	var modo := str(_tramo["modo"])
	if modo == "noche":
		_t_vela += delta
		if _t_vela >= CADA_VELA:
			_t_vela = 0.0
			_apunta("n_vela", snappedf(_noche.vela, 0.1), snappedf(_noche.repique, 1.0),
				snappedf(_noche.animas, 0.1))
		if _noche.encendida and _noche.vela < 20.0 and not _avisado_poca:
			_avisado_poca = true
			sonido.reproducir("reloj")
			_avisar("LA VELA SE ACABA · TOCA LA CAMPANA", ALERTA)
		elif _noche.vela > 35.0:
			_avisado_poca = false
		if _noche.terminada:
			_acabar_tramo("vela")
			return
	var segundos := float(_tramo["segundos"])
	if segundos > 0.0:
		# Los tres últimos segundos se oyen: quien aporrea no está mirando.
		var queda := int(ceil(segundos - _t_tramo))
		if queda <= 3 and queda >= 1 and queda != _ultimo_pitido:
			_ultimo_pitido = queda
			sonido.reproducir("reloj")
		if _t_tramo >= segundos:
			_acabar_tramo("tiempo")

func _mirar_tiro_cuna(lado: int) -> void:
	if _lado_cuna == lado and _reloj - _t_fin_cuna <= VENTANA_TIRO_CUNA:
		_apunta("tiro_cuna", "izq" if lado < 0 else "der")
		_lado_cuna = 0

# ------------------------------------------------------------------- lo que se ve

func _process(delta: float) -> void:
	super._process(delta)
	if _vista == null:
		return
	if not _jugando():
		return
	var modo := str(_tramo["modo"])
	var segundos := float(_tramo["segundos"])
	var izquierda := _persona
	var centro := ""
	var urgencia := 0.0
	match modo:
		"aire":
			izquierda += " · A TU AIRE"
		"apuntar":
			izquierda += " · APUNTANDO · %d DE %d" % [_i_tramo + 1, _tramos.size()]
		"aporrear":
			izquierda += " · APORREANDO SIN MIRAR · %d DE %d" % [_i_tramo + 1, _tramos.size()]
		"noche":
			izquierda += " · " + str(_tramo["clave"]).replace("noche", "NOCHE ")
	if segundos > 0.0:
		var queda := maxf(segundos - _t_tramo, 0.0)
		centro = _mmss(ceil(queda))
		urgencia = clampf(1.0 - queda / 10.0, 0.0, 1.0)
	else:
		centro = _mmss(_t_tramo)
	_vista.poner_cinta(izquierda, centro,
		"P: PAUSA · ESC: DEJARLO" if modo in ["noche", "aporrear"] else "B: NO VEO LA BOLA · P: PAUSA",
		urgencia)
	if modo == "noche":
		_vista.poner_noche({
			"vela": _noche.vela, "tope": _noche.vela_tope, "encendida": _noche.encendida,
			"en_saque": _noche.en_saque, "hora": _noche.hora,
			"animas": clampf(_noche.animas / maxf(_noche.animas_por_hora, 1.0), 0.0, 1.0),
			"horas_alba": _noche.horas_alba, "alba": _noche.alba,
			"repique": _noche.repique, "vale": _noche.segundos_de(_noche.repique),
			"campana": _noche.estado_campana(), "carga": _noche.carga,
		})

## En LA NOCHE la cifra grande del marcador es el REPIQUE que hay en la campana,
## y su campana es la nueva. Lo demás lo pinta como siempre.
##
## Y no solo jugando: en la pausa y en el cartel del final también, que si no la
## cifra grande saltaba del repique a los puntos de la mesa de hoy.
## Lo que dice la campana en la noche. La mesa grande, que tiene raíles que la
## cargan y no la tocan, dice cuáles sí.
func _pies_de_la_noche() -> Dictionary:
	return PIES_NOCHE

## Lo que el menú dice que dura la noche. La mesa grande dice otra cosa.
func _cuanto_dura_la_noche() -> String:
	return "unos 10 minutos"

func _refrescar_marcador() -> void:
	super._refrescar_marcador()
	if marcador == null:
		return
	# El panel de ayuda nace arriba a la derecha, donde la prueba pinta su reloj:
	# con la H abierta, el reloj se aparta a su izquierda.
	if _vista != null:
		_vista.hueco_derecha = marcador.hueco_de_la_ayuda()
	marcador.teclas_ayuda = Marcador.TECLAS if _estado == Estado.LIBRE else TECLAS_PRUEBA
	marcador.pies_campana = _pies_de_la_noche() if _pinta_noche() else Marcador.PIES_CAMPANA
	if not _pinta_noche():
		return
	marcador.puntos = int(round(_noche.repique))
	marcador.multiplicador = 1
	marcador.combo = 0.0
	marcador.carga = _noche.carga
	marcador.armada = _noche.armada
	marcador.tocando = clampf(_noche.sonando / maxf(_noche.sonando_tiempo, 0.01), 0.0, 1.0)

# ---------------------------------------------------------------------- carteles

func _ir_a_quien() -> void:
	_estado = Estado.QUIEN
	_fondo_jugando_solo()
	_vista.ocultar_cinta()
	_vista.ocultar_noche()
	_vista.mostrar_cartel("CASCABEL · %s · LA PRUEBA" % _titulo_mesa(), PackedStringArray([
		"Aquí se juega la mesa de tres maneras, y el juego apunta solo lo que pasa en cada una. Así luego hay números y no solo impresiones.",
		"¿Quién juega?",
	]), [["D", _nombres[0]], ["F", _nombres[1]], ["O", "OTRA PERSONA"]],
		"Para salir del todo: Alt + F4. Lo jugado queda guardado.")

func _ir_a_que() -> void:
	_estado = Estado.QUE
	_sesion = ""
	_fondo_jugando_solo()
	_vista.ocultar_cinta()
	_vista.ocultar_noche()
	_vista.mostrar_cartel("¿QUÉ JUGAMOS, %s?" % _persona, PackedStringArray(), [
		["1", "A MI AIRE · %s — Juega como juegues siempre. Sirve para saber cuánto dura la bola en tus manos." % _minutos(_min_aire)],
		["2", "APUNTAR CONTRA APORREAR · %d tramos de %s — Sirve para saber si en esta mesa apuntar da más que no apuntar." % [_n_tramos, _minutos(_min_tramo)]],
		["3", "LA NOCHE · %s — El boceto del juego nuevo: una vela que se gasta, una campana que la alimenta y cuatro horas hasta el alba." % _cuanto_dura_la_noche()],
		["4", _texto_mesa_libre()],
		["ESC", "CAMBIAR DE JUGADOR"],
	], "Todo se puede dejar a medias: lo jugado hasta ahí vale.")

## Detrás de los carteles de inicio la mesa se juega sola, con sus criaturas.
func _fondo_jugando_solo() -> void:
	if _mesa_p.campana_nueva:
		# Se vuelve a la campana de hoy: la que se le escribió a la mesa durante
		# la noche no es suya.
		_mesa_p.campana_nueva = false
		mesa.reiniciar_carga()
		_campana_armada = false
		_campana_recien = false
	piloto = true
	_criaturas(true)
	if not mesa.hay_bola_en_juego():
		_pide_bola = true

func _criaturas(dentro: bool) -> void:
	for c: Criatura in caza.principales():
		if c.activa != dentro:
			caza.activar(c.especie, dentro)

## Empieza lo que se ha elegido: abre el fichero y prepara los tramos.
func _empezar_sesion(sesion: String) -> void:
	_sesion = sesion
	_hechos.clear()
	_tramos.clear()
	_i_tramo = 0
	_reloj = 0.0
	if sesion == "libre":
		_estado = Estado.LIBRE
		piloto = false
		_criaturas(true)
		_vista.ocultar_cartel()
		_vista.poner_cinta("MESA LIBRE", "", "ESC: VOLVER", 0.0)
		_avisar("MESA LIBRE · NO SE APUNTA NADA", TENUE)
		return
	var orden := ""
	match sesion:
		"aire":
			_tramos.append({"clave": "aire", "modo": "aire", "segundos": _min_aire * 60.0,
				"saque_solo": false})
		"duelo":
			orden = _empieza if _empieza in ["apuntar", "aporrear"] else _orden_del_duelo()
			var otro := "aporrear" if orden == "apuntar" else "apuntar"
			for i in _n_tramos:
				var modo: String = orden if i % 2 == 0 else otro
				_tramos.append({"clave": "%s%d" % [modo, i / 2 + 1], "modo": modo,
					"segundos": _min_tramo * 60.0, "saque_solo": true})
		"noche":
			_tramos.append({"clave": "noche1", "modo": "noche", "segundos": 0.0,
				"saque_solo": false})
	_cabecera = {
		"mesa": _nombre_mesa(),
		"campo": _campo_de_mesa(),
		"fisica_hz": Engine.physics_ticks_per_second,
		"automatico": 1 if _automatico else 0,
		"subida_precio": _k,
		"min_aire": _min_aire, "min_tramo": _min_tramo, "tramos": _n_tramos,
		"criaturas": 0,
	}
	if orden != "":
		_cabecera["empieza"] = orden
	# Una lista: la grabadora escribe un renglón «# pieza=» por elemento.
	_cabecera["pieza"] = _piezas_de_mesa()
	var zonas := _zonas_de_mesa()
	if not zonas.is_empty():
		_cabecera["zona"] = zonas
	_ir_a_antes()

## La caja que envuelve las paredes de la mesa, en px de mesa: «x0;y0;x1;y1».
func _campo_de_mesa() -> String:
	var caja := Rect2()
	var hay := false
	for c in mesa.colisionadores:
		if c.tipo != Colisionador.Tipo.PARED:
			continue
		for punto: Vector2 in [c.a, c.b]:
			if not hay:
				caja = Rect2(punto, Vector2.ZERO)
				hay = true
			else:
				caja = caja.expand(punto)
	return "%d;%d;%d;%d" % [int(round(caja.position.x)), int(round(caja.position.y)),
		int(round(caja.end.x)), int(round(caja.end.y))]

## LA MESA PIEZA A PIEZA, para que la hoja la pueda dibujar: una línea
## «tipo;x1;y1;x2;y2;extra» por pieza, en px de mesa y enteros:
##   pared    segmento; extra «t» si la encuentra la bola del tablero, «a» si
##            solo existe para la de la cubierta alta
##   bumper · poste · platillo   centro; x2 = radio; y2 = 0
##   sling    segmento          diana   segmento; extra = banco
##   pala     eje; x2 = largo; y2 = lado (-1 izquierda, 1 derecha); extra «t»/«a»
##   torno    centro            rail    boca de entrada, boca de salida; extra = nombre
##   cubierta la caja que la envuelve; extra = sus vértices «x,y x,y ...»
## Se saca de las listas de la mesa ya construida, sin ningún número de CRIPTA
## escrito aquí: con otra mesa sale la suya. Si `_rotulo_de_pieza` le da nombre a
## una pieza, va detrás, en un séptimo campo.
func _piezas_de_mesa() -> PackedStringArray:
	var lineas := PackedStringArray()
	var n_bumper := 0
	var n_sling := 0
	var n_poste := 0
	for c in mesa.colisionadores:
		match c.tipo:
			Colisionador.Tipo.PARED, Colisionador.Tipo.PUERTA:
				# «t» si la bola del tablero la encuentra; «a» si solo existe para
				# la de la cubierta alta. Lo que solo es del túnel no se dibuja.
				var capa := ""
				if c.en_capa(Colisionador.CAPA_TABLERO):
					capa = "t"
				elif c.en_capa(Colisionador.CAPA_ALTA):
					capa = "a"
				if capa != "":
					lineas.append(_pieza("pared", c.a, c.b, capa))
			Colisionador.Tipo.BUMPER:
				lineas.append(_pieza("bumper", c.a, Vector2(c.radio, 0.0), "",
					_rotulo_de_pieza("bumper", n_bumper, c.a)))
				n_bumper += 1
			Colisionador.Tipo.SLINGSHOT:
				lineas.append(_pieza("sling", c.a, c.b, "",
					_rotulo_de_pieza("sling", n_sling, (c.a + c.b) * 0.5)))
				n_sling += 1
			Colisionador.Tipo.POSTE:
				lineas.append(_pieza("poste", c.a, Vector2(c.radio, 0.0), "",
					_rotulo_de_pieza("poste", n_poste, c.a)))
				n_poste += 1
			Colisionador.Tipo.TARGET:
				lineas.append(_pieza("diana", c.a, c.b, str(c.banco),
					_rotulo_de_pieza("diana", c.banco, (c.a + c.b) * 0.5)))
	var lados: Variant = mesa.get("lado_pala")
	for i in mesa.flippers.size():
		var f := mesa.flippers[i]
		var lado := -1 if f.eje.x < mesa.ANCHO * 0.5 else 1
		if lados is Array and i < (lados as Array).size():
			lado = int((lados as Array)[i])
		var capa_pala := "t" if f.en_capa(Colisionador.CAPA_TABLERO) else "a"
		lineas.append(_pieza("pala", f.eje, Vector2(f.longitud, lado), capa_pala,
			_rotulo_de_pieza("pala", i, f.eje)))
	for i in mesa.giradores.size():
		var g: Vector2 = mesa.giradores[i]
		lineas.append(_pieza("torno", g, Vector2.ZERO, "", _rotulo_de_pieza("torno", i, g)))
	for i in mesa.platillos.size():
		var pl := mesa.platillos[i]
		lineas.append(_pieza("platillo", pl.centro, Vector2(pl.radio, 0.0), "",
			_rotulo_de_pieza("platillo", i, pl.centro)))
	for i in mesa.rampas.size():
		var r := mesa.rampas[i]
		if r.puntos.size() < 2:
			continue
		lineas.append(_pieza("rail", r.puntos[0], r.puntos[r.puntos.size() - 1], r.nombre,
			_rotulo_de_pieza("rail", i, r.puntos[0])))
	for i in mesa.plataformas.size():
		var pf := mesa.plataformas[i]
		var vertices := pf.poligono
		if vertices.size() < 3:
			var reg := pf.region
			vertices = PackedVector2Array([reg.position, Vector2(reg.end.x, reg.position.y),
				reg.end, Vector2(reg.position.x, reg.end.y)])
		var caja := Rect2(vertices[0], Vector2.ZERO)
		var trozos := PackedStringArray()
		for v in vertices:
			caja = caja.expand(v)
			trozos.append("%d,%d" % [int(round(v.x)), int(round(v.y))])
		lineas.append(_pieza("cubierta", caja.position, caja.end, " ".join(trozos),
			_rotulo_de_pieza("cubierta", i, caja.get_center())))
	return lineas

func _pieza(tipo: String, p1: Vector2, p2: Vector2, extra: String, rotulo: String = "") -> String:
	var linea := "%s;%d;%d;%d;%d;%s" % [tipo, int(round(p1.x)), int(round(p1.y)),
		int(round(p2.x)), int(round(p2.y)), extra.replace(";", ",")]
	if rotulo != "":
		linea += ";" + rotulo.replace(";", ",")
	return linea

## El fichero se abre al EMPEZAR A JUGAR, no al elegir: quien entra a leer un
## cartel y se vuelve no deja un fichero vacío.
func _abrir_registro() -> void:
	_sello = Telemetria.sello()
	_pared0 = Time.get_ticks_msec()
	if not _grab.abrir(_dir_registro, _sello, _persona, _sesion, _cabecera):
		push_warning("PRUEBA: no se puede guardar en %s" % _dir_registro)

## Con qué empieza el duelo: alterna de una sesión a otra de la misma persona,
## para que el orden no favorezca siempre a la misma forma de jugar.
func _orden_del_duelo() -> String:
	var previas := 0
	var marca := "_%s_duelo" % Telemetria.para_fichero(_persona)
	var dir := DirAccess.open(_dir_registro)
	if dir != null:
		for nombre in dir.get_files():
			if nombre.ends_with(".csv") and nombre.contains(marca):
				previas += 1
	return "apuntar" if previas % 2 == 0 else "aporrear"

## El cartel de antes de un tramo, con la mesa parada y la bola servida.
func _ir_a_antes() -> void:
	_tramo = _tramos[_i_tramo]
	_estado = Estado.ANTES
	_preparar_mesa()
	_vista.ocultar_cinta()
	_vista.ocultar_noche()
	var modo := str(_tramo["modo"])
	var cuanto := _minutos(float(_tramo["segundos"]) / 60.0)
	var titulo := ""
	var parrafos := PackedStringArray()
	match modo:
		"aire":
			titulo = "A TU AIRE · %s" % cuanto.to_upper()
			parrafos = PackedStringArray([
				"Juega como juegues siempre. Las bolas no se acaban.",
				"Esta vez sin criaturas: se mide la mesa sola.",
				"Si en algún momento pierdes de vista la bola, pulsa B. Queda apuntado dónde estaba.",
				"A y D (o las flechas) son las palas. ESPACIO, mantenido, lanza.",
			])
		"apuntar":
			titulo = "TRAMO %d DE %d · APUNTAR" % [_i_tramo + 1, _tramos.size()]
			parrafos = PackedStringArray([
				"Juega lo mejor que sepas durante %s: mira la bola, elige a dónde tirar, párala en la pala si te sirve." % cuanto,
				"El juego saca la bola solo y siempre igual. Aquí solo cuentan las palas.",
				"Sin criaturas. Si pierdes de vista la bola, pulsa B.",
			])
		"aporrear":
			titulo = "TRAMO %d DE %d · APORREAR SIN MIRAR" % [_i_tramo + 1, _tramos.size()]
			parrafos = PackedStringArray([
				"Aparta la vista de la pantalla: mira al techo o cierra los ojos.",
				"Dale a las dos palas sin parar y sin ritmo fijo durante %s. No intentes acertar." % cuanto,
				"El juego saca la bola solo. Al acabar sonará un aviso; si hay alguien al lado, que te avise también.",
			])
		"noche":
			titulo = "LA NOCHE · BOCETO"
			parrafos = PackedStringArray([
				"La VELA es el tiempo que te queda. Se enciende con el primer toque de campana, o sola a los %d segundos. Encendida arde sola (en el saque no), y perder la bola le arranca %d segundos y derrama media campana." % [
					int(round(_noche.encendido_solo)), int(round(_noche.vela_por_drenaje))],
				"Todo lo que golpea la bola suma REPIQUE en la campana. Los raíles la cargan: llena, se arma al completar ese raíl, y la TOCA el siguiente que completes de estos cuatro: GALERÍA, TOBOGÁN, CORO o CATACUMBA. Entonces el repique entero baja a la vela.",
				"Cada HORA pide %d segundos ganados así, y cada una cuesta más. La cuarta es el ALBA: has ganado, y la noche sigue hasta que la vela se apague." % int(round(_noche.animas_por_hora)),
				"Es un boceto: sin criaturas ni mejoras, y con rótulos provisionales.",
			])
	_vista.mostrar_cartel(titulo, parrafos, [["ENTER", "EMPEZAR"], ["ESC", "VOLVER"]], "")

## La mesa, como al principio de una partida y sin criaturas.
func _preparar_mesa() -> void:
	var modo := str(_tramo["modo"])
	piloto = _automatico
	_criaturas(false)
	_mesa_p.campana_nueva = modo == "noche"
	mesa.reiniciar_targets()
	mesa.reiniciar_carga()
	_campana_armada = false
	_campana_recien = false
	puntos = 0
	multiplicador = 1
	_combo = 0.0
	bola_numero = 1
	for clave: String in cuentas:
		cuentas[clave] = 0
	for f in mesa.flippers:
		f.pulsado = false
	# El jugador automático empieza cada tramo de cero: sin un saque a medio
	# cargar ni un palazo a medias del tramo anterior.
	_carga_piloto = 0.0
	_pulso_i = 0.0
	_pulso_d = 0.0
	_descanso_i = 0.0
	_descanso_d = 0.0
	_izq_antes = false
	_der_antes = false
	mesa.nueva_bola()
	_pide_bola = false
	_noche.subida_precio = _k
	_noche.con_vela = modo == "noche"
	_noche.reiniciar()
	_refrescar_marcador()

func _empezar_tramo() -> void:
	if not _grab.abierta():
		_abrir_registro()
		if not _grab.abierta():
			# Sin fichero esta prueba no sirve: no se juega. ESC (o ENTER) vuelve
			# a elegir qué se juega, que es lo que hace el cartel de fin.
			_estado = Estado.FIN
			_vista.ocultar_cinta()
			_vista.ocultar_noche()
			_vista.mostrar_cartel("NO SE PUEDE GUARDAR", PackedStringArray([
				"No se puede escribir en esta carpeta:",
				_dir_registro,
				"Sin guardar lo que pasa, esta prueba no sirve, así que no se juega. Revisa que la carpeta exista y se pueda escribir en ella.",
			]), [["ESC", "VOLVER AL MENÚ"]], "")
			if _automatico:
				print("PRUEBA: no se puede guardar en %s" % _dir_registro)
			return
	_estado = Estado.JUGANDO
	_t_tramo = 0.0
	_t_pos = 0.0
	_x_pie = -1.0
	_t_volcado = 0.0
	_t_pared = 0.0
	_t_vela = 0.0
	_t_saque = 0.0
	_en_cuna = false
	_lado_cuna = 0
	_t_fin_cuna = -99.0
	_toques_hoy = 0
	_avisado_poca = false
	_ultimo_pitido = 0
	_vista.ocultar_cartel()
	var modo := str(_tramo["modo"])
	_apunta("tramo_ini", modo, snappedf(float(_tramo["segundos"]), 0.1))
	_apunta("saque")
	_noche.saque()
	match modo:
		"noche":
			_avisar("LA NOCHE EMPIEZA · LA VELA SE ENCIENDE CON EL PRIMER TOQUE, O SOLA A LOS %d s" % int(
				round(_noche.encendido_solo)), ORO)
		"aporrear":
			_avisar("SIN MIRAR · DALE A LAS PALAS", ORO)
		_:
			_avisar("TÚ JUEGAS", ORO)

## Acaba el tramo en curso y pone el cartel que toque.
func _acabar_tramo(motivo: String) -> void:
	if not _jugando():
		return
	var modo := str(_tramo["modo"])
	if _en_cuna:
		_en_cuna = false
		_apunta("cuna", 0)
	# «n_fin» es que la vela se ha apagado. Una noche dejada a medias o cerrada no
	# lo es: eso lo dice el motivo del «tramo_fin».
	if modo == "noche" and motivo == "vela":
		_apunta("n_fin", snappedf(_noche.reloj, 0.01), _noche.horas_cumplidas,
			1 if _noche.alba else 0)
	_apunta("tramo_fin", motivo, snappedf(_t_tramo, 0.01), puntos)
	_grab.volcar()
	_hechos.append({
		"clave": str(_tramo["clave"]), "modo": modo, "motivo": motivo,
		"segundos": _t_tramo, "bolas": _noche.drenajes, "toques": _noche.toques,
		"toques_hoy": _toques_hoy, "soltado": _noche.repique_soltado,
		"horas": _noche.horas_cumplidas, "alba": _noche.alba,
		"mayor": _noche.mayor_toque, "puntos": puntos,
	})
	sonido.reproducir("salvaguarda")
	mesa.retirar_bolas()
	_pide_bola = false
	for f in mesa.flippers:
		f.pulsado = false
	_vista.ocultar_cinta()
	_vista.ocultar_noche()
	if _automatico:
		print("PRUEBA: %s %s en %.1f s · bolas %d · toques %d · bajó %d · horas %d" % [
			str(_tramo["clave"]), motivo, _t_tramo, _noche.drenajes, _noche.toques,
			int(_noche.repique_soltado), _noche.horas_cumplidas])
	if motivo == "abandono":
		_cerrar_sesion()
		return
	var hecho: Dictionary = _hechos[_hechos.size() - 1]
	if modo == "noche":
		_estado = Estado.FIN
		_vista.mostrar_cartel("LA VELA SE APAGA", PackedStringArray([
			"La noche duró %s." % _mmss(_noche.reloj),
			("Viste el ALBA, y cumpliste %d horas." % _noche.horas_cumplidas) if _noche.alba
				else ("Horas cumplidas: %d de %d. No llegaste a ver el alba." % [
					_noche.horas_cumplidas, _noche.horas_alba]),
			"La campana tocó %d veces. El toque más grande: %s." % [_noche.toques,
				_miles(_noche.mayor_toque)],
		]), [["ENTER", "OTRA NOCHE"], ["ESC", "VOLVER"]], "")
		return
	_i_tramo += 1
	if _i_tramo < _tramos.size():
		_estado = Estado.DESCANSO
		# La comparación entre apuntar y aporrear NO se enseña hasta el final: quien
		# la ve a medias juega el tramo siguiente de otra manera. Ni una cifra del
		# tramo: ni puntos, ni bolas, ni toques.
		var parrafos := PackedStringArray(["Tramo hecho. Las cifras, al final."])
		# Y el marcador de la esquina tampoco: seguía enseñando los puntos y la bola
		# del tramo recién jugado. Ya están apuntados (`tramo_fin` y `_hechos`), y el
		# cartel del tramo siguiente los iba a poner a cero igual.
		puntos = 0
		bola_numero = 1
		multiplicador = 1
		_combo = 0.0
		for clave: String in cuentas:
			cuentas[clave] = 0
		var siguiente := str(_tramos[_i_tramo]["modo"])
		_vista.mostrar_cartel("TRAMO %d DE %d · HECHO" % [_i_tramo, _tramos.size()], parrafos,
			[["ENTER", "SIGUIENTE: %s" % ("APUNTAR" if siguiente == "apuntar" else "APORREAR SIN MIRAR")],
			["ESC", "DEJARLO AQUÍ"]], "Descansa lo que quieras: el reloj está parado.")
		return
	_estado = Estado.FIN
	_grab.cerrar()
	var fin := PackedStringArray([_renglon_de(hecho)])
	if _sesion == "duelo":
		fin = PackedStringArray([_marcha_del_duelo(), _lectura_del_duelo()])
	fin.append("Lo demás está en la hoja de resultados: cierra con Alt + F4 y, si has entrado con JUGAR.bat, se abre sola.")
	_vista.mostrar_cartel("HECHO · GRACIAS, %s" % _persona, fin, [["ESC", "VOLVER AL PRINCIPIO"]],
		"Guardado en %s" % _dir_registro)

func _renglon_de(h: Dictionary) -> String:
	return "Bolas perdidas: %d · La campana tocó %d veces · Puntos: %s" % [int(h["bolas"]),
		int(h["toques_hoy"]), _miles(float(h["puntos"]))]

## Lo que baja de la campana por minuto, de media, jugando de una forma.
func _media_de(modo: String) -> float:
	var suma := 0.0
	var n := 0
	for h: Dictionary in _hechos:
		if str(h["modo"]) == modo and str(h["motivo"]) == "tiempo" and float(h["segundos"]) > 1.0:
			suma += float(h["soltado"]) / (float(h["segundos"]) / 60.0)
			n += 1
	return suma / float(n) if n > 0 else -1.0

func _marcha_del_duelo() -> String:
	var a := _media_de("apuntar")
	var b := _media_de("aporrear")
	if a < 0.0 and b < 0.0:
		return ""
	var trozos := PackedStringArray()
	if a >= 0.0:
		trozos.append("APUNTANDO, %s por minuto" % _miles(a))
	if b >= 0.0:
		trozos.append("APORREANDO, %s por minuto" % _miles(b))
	return "Con las reglas nuevas, de la campana habría bajado: " + " · ".join(trozos) + "."

func _lectura_del_duelo() -> String:
	var a := _media_de("apuntar")
	var b := _media_de("aporrear")
	if a < 0.0 or b < 0.0:
		return "No hay tramos completos de las dos formas para comparar."
	if a <= 0.0:
		# Los tramos están completos, pero apuntando no tocó la campana ni una vez:
		# no hay por qué dividir, y decir que «no hay tramos» sería mentira.
		return "Apuntando, la campana no llegó a bajar nada: no hay con qué comparar."
	var parte := 100.0 * b / a
	var texto := "Aporreando sacas el %d %% de lo que sacas apuntando. " % int(round(parte))
	if parte < 60.0:
		texto += "En esta mesa apuntar da bastante más."
	elif parte <= 80.0:
		texto += "Con una sola prueba no se puede decidir: repetidla otro día y se juntan las dos."
	else:
		texto += "Aporrear da casi lo mismo que apuntar. Antes de sacar conclusiones, repetidla otro día."
	return texto

## Deja la sesión: cierra el fichero y vuelve a elegir qué jugar.
func _cerrar_sesion() -> void:
	_grab.cerrar()
	_vista.ocultar_cinta()
	_vista.ocultar_noche()
	if _automatico:
		_siguiente_auto()
	else:
		_ir_a_que()

## ENTER en un cartel: lo que toque después.
func _seguir() -> void:
	match _estado:
		Estado.DESCANSO:
			# Del descanso se pasa al cartel del tramo siguiente, que dice cómo
			# se juega: no es lo mismo que el anterior.
			_ir_a_antes()
		Estado.ANTES:
			_empezar_tramo()
		Estado.PAUSA:
			_estado = Estado.JUGANDO
			_vista.ocultar_cartel()
			_apunta("pausa", 0)
		Estado.FIN:
			if _sesion == "noche" and _grab.abierta():
				if _automatico:
					_noches_auto -= 1
					if _noches_auto <= 0:
						_cerrar_sesion()
						return
				_tramos.append({"clave": "noche%d" % (_tramos.size() + 1), "modo": "noche",
					"segundos": 0.0, "saque_solo": false})
				_i_tramo = _tramos.size() - 1
				_ir_a_antes()
				_empezar_tramo()
			else:
				_cerrar_sesion()

## ESC en un cartel: volver atrás.
func _volver() -> void:
	match _estado:
		Estado.QUE:
			_ir_a_quien()
		Estado.ANTES, Estado.DESCANSO, Estado.FIN:
			_cerrar_sesion()
		Estado.PAUSA:
			_estado = Estado.JUGANDO
			_acabar_tramo("abandono")
		Estado.LIBRE:
			_vista.ocultar_cinta()
			_ir_a_que()

func _pausar() -> void:
	if not _jugando():
		return
	_apunta("pausa", 1)
	_grab.volcar()
	_estado = Estado.PAUSA
	for f in mesa.flippers:
		f.pulsado = false
	_vista.mostrar_cartel("EN PAUSA", PackedStringArray([
		"El reloj está parado y la mesa también.",
	]), [["ENTER", "SEGUIR"], ["ESC", "DEJARLO AQUÍ (lo jugado vale)"]], "")

## Sin manos: la siguiente sesión de la cola, o el final.
func _siguiente_auto() -> void:
	if _auto.is_empty():
		_estado = Estado.FIN
		_sesion = ""
		piloto = false
		# Ya no hay nada que jugar solo: desde aquí manda el teclado.
		_automatico = false
		_vista.mostrar_cartel("PRUEBA SIN MANOS · HECHA", PackedStringArray([
			"Guardado en %s" % _dir_registro]), [], "")
		print("PRUEBA: auto terminado en %s" % _dir_registro)
		return
	var paso: Dictionary = _auto.pop_front()
	var modo := str(paso["modo"])
	match modo:
		"aire":
			_min_aire = float(paso["valor"])
		"duelo":
			_min_tramo = float(paso["valor"])
		"noche":
			_noches_auto = maxi(int(round(float(paso["valor"]))), 1)
	_empezar_sesion(modo)

# ------------------------------------------------------------------------ teclas

func _unhandled_key_input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo:
		return
	var k := tecla.physical_keycode
	var entra := k == KEY_ENTER or k == KEY_KP_ENTER
	match _estado:
		Estado.QUIEN:
			match k:
				KEY_D:
					_persona = _nombres[0]
				KEY_F:
					_persona = _nombres[1]
				KEY_O:
					_persona = "INVITADO"
				_:
					_teclas_de_mirar(evento, k)
					return
			_ir_a_que()
		Estado.QUE:
			match k:
				KEY_1, KEY_KP_1:
					_empezar_sesion("aire")
				KEY_2, KEY_KP_2:
					_empezar_sesion("duelo")
				KEY_3, KEY_KP_3:
					_empezar_sesion("noche")
				KEY_4, KEY_KP_4:
					_empezar_sesion("libre")
				KEY_ESCAPE:
					_volver()
				_:
					_teclas_de_mirar(evento, k)
		Estado.ANTES, Estado.DESCANSO, Estado.FIN:
			if entra:
				_seguir()
			elif k == KEY_ESCAPE:
				_volver()
			else:
				_teclas_de_mirar(evento, k)
		Estado.PAUSA:
			if entra or k == KEY_P:
				_seguir()
			elif k == KEY_ESCAPE:
				_volver()
		Estado.JUGANDO:
			match k:
				KEY_B:
					var b := mesa.bola_en_peligro()
					_apunta("no_veo", snappedf(b.pos.x, 1.0), snappedf(b.pos.y, 1.0), _nombre_de_camara())
					_avisar("APUNTADO: NO SE VEÍA LA BOLA", TENUE)
				KEY_P, KEY_ESCAPE:
					_pausar()
				_:
					_teclas_de_mirar(evento, k)
		Estado.LIBRE:
			if k == KEY_ESCAPE:
				_volver()
			elif not _tecla_de_mesa_libre(k):
				super._unhandled_key_input(evento)

## Las teclas de la escena de siempre que no cambian la partida: cámara,
## calidad, ayuda y captura. Las que sí la cambian (bola nueva, bola extra,
## jugador automático, criaturas) no pasan mientras se mide.
func _teclas_de_mirar(evento: InputEvent, k: Key) -> void:
	if k in [KEY_C, KEY_X, KEY_G, KEY_H, KEY_F12]:
		super._unhandled_key_input(evento)

## La prueba se cierra con Alt + F4: aquí se apunta que se cerró y se guarda.
func _notification(que: int) -> void:
	if que == NOTIFICATION_WM_CLOSE_REQUEST or que == NOTIFICATION_PREDELETE:
		if _grab != null and _grab.abierta():
			if _estado == Estado.JUGANDO:
				_apunta("tramo_fin", "cierre", snappedf(_t_tramo, 0.01), puntos)
			elif _estado == Estado.PAUSA:
				# En pausa `_apunta` no escribe (no se está jugando): va directo.
				_grab.apuntar(_reloj, str(_tramo.get("clave", "")), "tramo_fin", "cierre",
					snappedf(_t_tramo, 0.01), puntos,
					mesa != null and mesa.descarga_restante > 0.0)
			_grab.cerrar()

# ---------------------------------------------------------------------- utilidades

## 12345.6 → "12.346"
func _miles(valor: float) -> String:
	var n := int(round(absf(valor)))
	var texto := str(n)
	var salida := ""
	while texto.length() > 3:
		salida = "." + texto.substr(texto.length() - 3) + salida
		texto = texto.substr(0, texto.length() - 3)
	return ("-" if valor < -0.5 else "") + texto + salida

## 222.0 → "3:42"
func _mmss(segundos: float) -> String:
	var s := int(maxf(segundos, 0.0))
	return "%d:%02d" % [s / 60, s % 60]

## 20.0 → "20 minutos"; 0.5 → "30 segundos"
func _minutos(minutos: float) -> String:
	if minutos < 1.0:
		return "%d segundos" % int(round(minutos * 60.0))
	if is_equal_approx(minutos, round(minutos)):
		return "%d minutos" % int(round(minutos))
	return "%.1f minutos" % minutos
