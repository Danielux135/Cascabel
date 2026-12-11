extends SceneTree

## LA SONDA DE LA CAMPANA DEL SUELO («disco») de UNA NOCHE. Abre la escena de
## verdad, para la física, clava la bola y FUERZA la campana paso a paso (no
## espera a que pase). Comprueba:
##
##   1. EL ENCHUFE: el mundo tiene la noche y los números de la escena, y
##      `interruptor()` dice lo que traen los números (y, sin la clave, el valor
##      por defecto).
##   2. LOS DOS DISCOS existen (nave y ábside), delante de sus palas, fuera del
##      reflejo, con UN material (el mismo estado), y se ven los dos.
##   3. SIGUEN A LA CAMPANA en cada paso: vacía, cada entrada (destello y avance
##      animado, no a saltos), llena, armada (y el latido, a 1,2 por segundo), al
##      sonar (la onda propia y el rescoldo, también si la noche empieza a sonar
##      sin que nadie llame a `toque()`).
##   4. EL RESPLANDOR VIEJO, bajo la campana grande: con `[sala] disco = true`
##      no se enciende nunca; con `false` no hay discos y vuelve.
##   5. EL TRAZO del toque sale del disco de la planta donde está la bola (en la
##      nave, del de la nave; en el ábside, del del ábside), y la tira dibujada
##      empieza ahí. Con `disco = false`, no sale del disco.
##   6. LA CAMPANILLA: con `[sala] campanilla = false` no está a la vista ni
##      suelta chispas; con `true`, sí.
##   7. SIN NOCHE (como en `ver_sala --sin-noche`), ningún disco y ningún error.
##
## Los interruptores se fuerzan con unos números de mentira (no lee los valores
## de `numeros.cfg`, que se afinan jugando). Una línea por fallo y, al final,
## «sonda_disco: N comprobaciones, M fallos».
##
##   python -X utf8 cripta3d/herramientas/godot3d.py crudo --tiempo 600 --lineas 0 -- \
##     --path C:/dev/tilt-os-3d --windowed --fixed-fps 60 \
##     --script res://cripta3d/una_noche/sonda_disco.gd -- --sin-pausa-foco
##
## PARA VER QUE FALLA cuando debe: `--sustituir=res://ruta.gd=C:/copia_rota.gd`
## (se puede repetir) carga la copia en lugar del fichero del repo, antes de abrir
## la escena. Las copias rotas van FUERA del repo.

const ESCENA := "res://cripta3d/una_noche/una_noche.tscn"
const Nucleo := preload("res://cripta3d/mundo_cripta.gd")
const FPS := 60.0
## Dónde se clava la bola: en la nave y en el ábside, fuera de los discos.
const BOLA_NAVE := Vector2(140.0, 1020.0)
const BOLA_ABSIDE := Vector2(128.0, 400.0)
## Lo que se espera, escrito a mano (no leído del módulo que se prueba).
const LATIDO_HZ := 1.2
const Z_PALAS_NAVE := 12.0
const Z_PALAS_ABSIDE := 5.0
const RUTA_ATREZZO := "res://cripta3d/una_noche/mundo/atrezzo.gd"
const BOCA_CAMPANA := Vector3(1.60, 1.33, 7.42)

class NumerosFalsos:
	extends RefCounted
	var tabla := {}
	func dame(s: String, k: String, d: Variant) -> Variant:
		return tabla.get("%s.%s" % [s, k], d)

var inst: Node = null
var mn: Object = null
var disco: Object = null
var r: Object = null
var sitio := BOLA_NAVE
var falsos := NumerosFalsos.new()
var _n := 0
var _f := 0
## Lo que se vigila en cada cuadro (el resplandor viejo con el disco puesto).
var _vigilar_resplandor := false
var _resplandor_visto := 0

func _initialize() -> void:
	_correr()

func _comprobar(nombre: String, bien: bool, detalle: String = "") -> void:
	_n += 1
	if not bien:
		_f += 1
		print("FALLO: %s%s" % [nombre, (" · " + detalle) if detalle != "" else ""])

func _cuadros(k: int) -> void:
	for _i in k:
		await process_frame
		_clavar()
		if _vigilar_resplandor:
			var res: Object = _resplandor()
			if res != null and (res as GeometryInstance3D).visible:
				_resplandor_visto += 1

func _segundos(s: float) -> void:
	await _cuadros(int(ceil(s * FPS)))

func _clavar() -> void:
	if inst == null or inst.mesa == null:
		return
	var b = inst.mesa.bola_en_peligro()
	if b == null:
		return
	b.en_carril = false
	b.rampa = -1
	b.platillo = -1
	b.capa = 0
	b.pos = sitio
	b.vel = Vector2.ZERO

func _resplandor() -> Object:
	var at: Object = mn.modulo("atrezzo")
	return at.get("_resplandor") as Object if at != null else null

func _campana(carga: float, armada: bool, sonando: float = 0.0) -> void:
	r.carga = carga
	r.armada = armada
	r.sonando = sonando
	r.llena_por = ""
	# El espejo de la mesa, que es lo que lee el resplandor viejo.
	inst.mesa.carga = carga
	inst.mesa.descarga_armada = armada
	inst.mesa.descarga_restante = sonando

func _param(nombre: String) -> float:
	var nave: MeshInstance3D = disco.get("_nave")
	return float((nave.material_override as ShaderMaterial).get_shader_parameter(nombre))

func _estado() -> Dictionary:
	return disco.call("estado")

func _sustituir() -> void:
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("--sustituir="):
			continue
		var par := a.trim_prefix("--sustituir=")
		var corte := par.find("=", 6)
		var ruta := par.substr(0, corte)
		var copia := par.substr(corte + 1)
		var res := load(copia)
		if res == null:
			print("FALLO: no carga la copia %s" % copia)
			_f += 1
			continue
		res.take_over_path(ruta)
		print("sonda_disco: %s → %s" % [ruta, copia])

func _correr() -> void:
	_sustituir()
	inst = (load(ESCENA) as PackedScene).instantiate()
	root.add_child(inst)
	for _i in 6000:
		if not inst._cargando:
			break
		await process_frame
	await _cuadros(20)
	inst.set_physics_process(false)
	mn = inst._mundo_n
	r = inst._reglas
	r.encendida = true
	r.vela = 150.0

	# ---- 1. EL ENCHUFE
	_comprobar("(1) el mundo tiene la noche de la escena", mn.noche == r)
	_comprobar("(1) el mundo tiene los números de la escena", mn.numeros == inst._num)
	var buenos: Object = mn.numeros
	falsos.tabla = {"sala.disco": false, "sala.campanilla": true}
	mn.numeros = falsos
	_comprobar("(1) interruptor() dice lo que traen los números",
		not mn.interruptor("sala", "disco", true) and mn.interruptor("sala", "campanilla", false))
	_comprobar("(1) interruptor() sin la clave da el valor por defecto",
		mn.interruptor("sala", "no_existe", true) and not mn.interruptor("sala", "no_existe", false))
	mn.numeros = null
	_comprobar("(1) interruptor() sin números da el valor por defecto",
		mn.interruptor("sala", "disco", true) and not mn.interruptor("sala", "disco", false))
	falsos.tabla = {}
	mn.numeros = falsos

	# ---- 2. LOS DOS DISCOS
	disco = mn.get("_disco")
	_comprobar("(2) hay módulo «disco»", disco != null)
	if disco == null:
		_acabar()
		return
	_campana(0.0, false)
	await _segundos(0.5)
	var nave: MeshInstance3D = disco.get("_nave")
	var abside: MeshInstance3D = disco.get("_abside")
	_comprobar("(2) hay un disco en la nave y otro en el ábside", nave != null and abside != null)
	_comprobar("(2) se ven los dos", int(disco.call("visibles")) == 2 and nave.visible and abside.visible)
	_comprobar("(2) los dos con el mismo material (el mismo estado)",
		nave.material_override != null and nave.material_override == abside.material_override)
	_comprobar("(2) fuera del reflejo (CAPA_SIN_REFLEJO)",
		nave.layers == Nucleo.CAPA_SIN_REFLEJO and abside.layers == Nucleo.CAPA_SIN_REFLEJO,
		"%d %d" % [nave.layers, abside.layers])
	_comprobar("(2) el de la nave, delante de sus palas", nave.global_position.z < Z_PALAS_NAVE
		and nave.global_position.z > 10.5, str(nave.global_position))
	_comprobar("(2) el del ábside, delante de las suyas", abside.global_position.z < Z_PALAS_ABSIDE
		and abside.global_position.z > 3.8, str(abside.global_position))
	_comprobar("(2) a ras de suelo", absf(nave.global_position.y) < 0.03 and absf(abside.global_position.y) < 0.03)

	# ---- 3. SIGUEN A LA CAMPANA
	_comprobar("(3) vacía: carga 0, sin armar", _param("carga") < 0.001 and _param("armada") < 0.001)
	_campana(0.3, false)
	await _cuadros(1)
	_comprobar("(3) una entrada: destello", float(_estado()["destello"]) > 0.9)
	_comprobar("(3) una entrada: el oro avanza animado, no de golpe", _param("carga") < 0.1,
		"%.3f" % _param("carga"))
	await _segundos(1.0)
	_comprobar("(3) cargando: el disco llega a la carga (0,3)", absf(_param("carga") - 0.3) < 0.005,
		"%.3f" % _param("carga"))
	_comprobar("(3) el destello se apaga", float(_estado()["destello"]) < 0.01)
	_campana(0.6, false)
	await _segundos(0.1)
	var a_medias := _param("carga")
	_comprobar("(3) segunda entrada: a medio camino", a_medias > 0.3 and a_medias < 0.6, "%.3f" % a_medias)
	await _segundos(1.0)
	_comprobar("(3) llega a 0,6", absf(_param("carga") - 0.6) < 0.005, "%.3f" % _param("carga"))
	_campana(1.0, false)
	await _segundos(1.0)
	_comprobar("(3) llena: carga 1, sin armar", absf(_param("carga") - 1.0) < 0.005 and _param("armada") < 0.001)
	_campana(1.0, true)
	await _segundos(1.0)
	_comprobar("(3) armada", _param("armada") > 0.999)
	# El latido: igual al cabo de un periodo, al revés al cabo de medio.
	var l0 := _param("latido")
	await _cuadros(int(round(FPS / LATIDO_HZ)))
	var l1 := _param("latido")
	await _cuadros(int(round(FPS / LATIDO_HZ * 0.5)))
	var l2 := _param("latido")
	_comprobar("(3) late a 1,2 por segundo", absf(l1 - l0) < 0.03 and absf(l2 - (1.0 - l1)) < 0.03,
		"%.3f %.3f %.3f" % [l0, l1, l2])
	var vistos: Array[float] = []
	for _k in 30:
		await _cuadros(1)
		vistos.append(_param("latido"))
	_comprobar("(3) el latido se mueve", vistos.max() - vistos.min() > 0.3)
	# AL SONAR, como en el juego: se vacía, suena y la escena llama a toque().
	_campana(0.0, false, r.sonando_tiempo)
	mn.toque(15.0)
	await _cuadros(1)
	_comprobar("(3) al sonar: empieza la onda", float(_estado()["vacia"]) >= 0.0
		and float(_estado()["vacia"]) < 0.1, str(_estado()["vacia"]))
	_comprobar("(3) al sonar: el oro se va con la onda (carga 0)", _param("carga") < 0.001)
	await _segundos(0.45)
	var v := float(_estado()["vacia"])
	_comprobar("(3) la onda va por la mitad", v > 0.3 and v < 0.7, "%.3f" % v)
	await _segundos(0.8)
	_comprobar("(3) la onda acaba", float(_estado()["vacia"]) < 0.0)
	r.sonando = r.sonando_tiempo * 0.5
	inst.mesa.descarga_restante = r.sonando
	await _cuadros(2)
	_comprobar("(3) mientras suena, un rescoldo que se apaga con lo que queda",
		absf(float(_estado()["rescoldo"]) - 0.5) < 0.02, str(_estado()["rescoldo"]))
	_campana(0.0, false)
	await _segundos(5.0)
	_comprobar("(3) acabado el toque, sin rescoldo", float(_estado()["rescoldo"]) < 0.01)
	# La noche empieza a sonar sin que nadie llame a toque(): también hay onda.
	_campana(1.0, true)
	await _segundos(1.0)
	_campana(0.0, false, r.sonando_tiempo)
	await _cuadros(2)
	_comprobar("(3) suena sin toque(): también hay onda", float(_estado()["vacia"]) >= 0.0)
	_campana(0.0, false)
	await _segundos(1.5)

	# ---- 4. EL RESPLANDOR VIEJO
	var at: Object = mn.modulo("atrezzo")
	_comprobar("(4) el atrezzo es el de la demo", at != null
		and (at.get_script() as Script).resource_path == RUTA_ATREZZO,
		(at.get_script() as Script).resource_path if at != null else "sin atrezzo")
	_resplandor_visto = 0
	_vigilar_resplandor = true
	_campana(1.0, true)
	await _segundos(3.0)
	_vigilar_resplandor = false
	_comprobar("(4) con disco = true, armada, el resplandor viejo no se enciende ni un cuadro",
		_resplandor_visto == 0, "%d cuadros" % _resplandor_visto)
	falsos.tabla = {"sala.disco": false}
	await _segundos(3.0)
	var res: Object = _resplandor()
	_comprobar("(4) con disco = false no hay discos", int(disco.call("visibles")) == 0
		and not nave.visible and not abside.visible)
	_comprobar("(4) con disco = false, armada, vuelve el resplandor viejo", res != null
		and (res as GeometryInstance3D).visible and float(at.get("_f_resplandor")) > 0.9,
		str(at.get("_f_resplandor")) if at != null else "")
	falsos.tabla = {}
	await _segundos(0.5)
	_comprobar("(4) y al volver a true, los discos vuelven y el viejo se va",
		int(disco.call("visibles")) == 2 and res != null and not (res as GeometryInstance3D).visible)

	# ---- 5. EL TRAZO
	var cand: Object = mn.get("_candelero")
	for planta: String in ["nave", "abside"]:
		sitio = BOLA_NAVE if planta == "nave" else BOLA_ABSIDE
		_campana(1.0, true)
		await _segundos(3.0)
		var punto: Vector3 = disco.call("punto_jiron")
		var centro: MeshInstance3D = nave if planta == "nave" else abside
		_comprobar("(5) %s: el punto del trazo es el centro de su disco" % planta,
			Vector2(punto.x, punto.z).distance_to(Vector2(centro.global_position.x, centro.global_position.z)) < 0.001,
			"%s / %s" % [str(punto), str(centro.global_position)])
		_campana(0.0, false, r.sonando_tiempo)
		mn.toque(15.0)
		await _cuadros(1)
		_comprobar("(5) %s: hay trazo y sale de un punto del mundo" % planta,
			float(cand.get("_jiron_t")) >= 0.0 and bool(cand.get("_jiron_de_campana")))
		var origen: Vector3 = cand.get("_jiron_origen")
		_comprobar("(5) %s: el trazo sale del disco de esta planta" % planta,
			origen.distance_to(punto) < 0.001, "%s / %s" % [str(origen), str(punto)])
		await _segundos(0.1)
		var cola := _cola_del_jiron(cand)
		_comprobar("(5) %s: la tira dibujada empieza en el disco" % planta,
			cola.x < 1e5 and cola.distance_to(punto) < 0.05, "%s / %s" % [str(cola), str(punto)])
		_campana(0.0, false)
		await _segundos(1.5)
	sitio = BOLA_NAVE
	falsos.tabla = {"sala.disco": false}
	_campana(1.0, true)
	await _segundos(3.0)
	_campana(0.0, false, r.sonando_tiempo)
	mn.toque(15.0)
	await _cuadros(1)
	var desde: Vector3 = cand.get("_jiron_origen")
	var del_disco: bool = float(cand.get("_jiron_t")) >= 0.0 and bool(cand.get("_jiron_de_campana")) \
		and desde.distance_to(Vector3(2.0, desde.y, 11.28)) < 0.2
	_comprobar("(5) con disco = false, el trazo no sale del disco", not del_disco, str(desde))
	_comprobar("(5) con disco = false, si sale de la sala, es de la campana grande",
		not bool(cand.get("_jiron_de_campana")) or float(cand.get("_jiron_t")) < 0.0
		or desde.distance_to(BOCA_CAMPANA) < 0.001, str(desde))
	falsos.tabla = {}
	_campana(0.0, false)
	await _segundos(1.5)

	# ---- 6. LA CAMPANILLA
	_comprobar("(6) el candelero dice si la campanilla está a la vista", cand.has_method("esquila_a_la_vista"))
	if cand.has_method("esquila_a_la_vista"):
		_campana(1.0, true)
		await _segundos(1.0)
		_comprobar("(6) con campanilla = false no está a la vista", not bool(cand.call("esquila_a_la_vista")))
		# Lo que se dibuja de verdad, no lo que dice el candelero de sí mismo.
		var mmi: MultiMeshInstance3D = cand.get("_mmi_esquila")
		_comprobar("(6) con campanilla = false la esquila no se dibuja", mmi == null or not mmi.visible
			or mmi.multimesh.visible_instance_count == 0,
			"%d" % mmi.multimesh.visible_instance_count if mmi != null else "")
		var chispas := 0
		for _k in 60:
			await _cuadros(1)
			for c: Dictionary in cand.get("_chispas"):
				if float(c["t"]) >= 0.0:
					chispas += 1
		mn.derrame()
		await _cuadros(10)
		for c: Dictionary in cand.get("_chispas"):
			if float(c["t"]) >= 0.0:
				chispas += 1
		_comprobar("(6) con campanilla = false no suelta chispas (armada ni al derramar)", chispas == 0,
			"%d" % chispas)
		var bordes_sin: int = (cand.call("_contorno") as Array).size()
		falsos.tabla = {"sala.campanilla": true}
		await _segundos(1.0)
		_comprobar("(6) con campanilla = true está a la vista", bool(cand.call("esquila_a_la_vista")))
		var bordes_con: int = (cand.call("_contorno") as Array).size()
		_comprobar("(6) con campanilla = true la caja del candelero cuenta la horca y la esquila",
			bordes_con > bordes_sin, "%d / %d puntos" % [bordes_sin, bordes_con])
		var chispas_con := 0
		for _k in 60:
			await _cuadros(1)
			for c: Dictionary in cand.get("_chispas"):
				if float(c["t"]) >= 0.0:
					chispas_con += 1
		_comprobar("(6) con campanilla = true, armada, suelta chispas", chispas_con > 0)
		falsos.tabla = {}
		_campana(0.0, false)
		await _segundos(0.5)
		_comprobar("(6) al volver a false, la esquila deja de dibujarse", not bool(cand.call("esquila_a_la_vista"))
			and (mmi == null or not mmi.visible or mmi.multimesh.visible_instance_count == 0),
			"%d" % mmi.multimesh.visible_instance_count if mmi != null else "")

	# ---- 7. SIN NOCHE
	mn.noche = null
	await _segundos(0.5)
	_comprobar("(7) sin noche no se ve ningún disco", int(disco.call("visibles")) == 0)
	mn.noche = r
	await _segundos(0.5)
	_comprobar("(7) con la noche de vuelta, los dos", int(disco.call("visibles")) == 2)
	mn.numeros = buenos
	_acabar()

## Dónde empieza (la cola) la tira del jirón, en el mundo. Sin tira, muy lejos.
func _cola_del_jiron(cand: Object) -> Vector3:
	var malla: ImmediateMesh = cand.get("_jiron_malla")
	var cam: Camera3D = cand.get("_cam")
	if malla == null or cam == null or malla.get_surface_count() == 0:
		return Vector3.ONE * 1e6
	var v: PackedVector3Array = malla.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	if v.size() < 2:
		return Vector3.ONE * 1e6
	var medio := (v[v.size() - 1] + v[v.size() - 2]) * 0.5
	return cam.global_transform * medio

func _acabar() -> void:
	print("sonda_disco: %d comprobaciones, %d fallos" % [_n, _f])
	quit(1 if _f > 0 else 0)
