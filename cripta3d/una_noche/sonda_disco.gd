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
##      2b. Y SALEN EN LA PANTALLA: dentro del disco de la nave el suelo luce
##      más que sin disco, y armado mucho más (se mira la imagen dibujada, no
##      los números del sombreador).
##      2c. ARMADA NO SE QUEMA: en lo alto del latido, como mucho un
##      `QUEMADO_MAX` del disco de la nave a 245 o más de claridad, y se sigue
##      viendo dibujo (la claridad varía por dentro: `DIBUJO_MIN`).
##   3. SIGUEN A LA CAMPANA en cada paso: vacía, cada entrada (destello y avance
##      animado, no a saltos), llena, armada (y el latido, a 1,2 por segundo), al
##      sonar (la onda propia y el rescoldo, también si la noche empieza a sonar
##      sin que nadie llame a `toque()`).
##   4. EL RESPLANDOR VIEJO, bajo la campana grande: con `[sala] disco = true`
##      no se enciende nunca; con `false` no hay discos y vuelve.
##   5. EL TRAZO del toque sale del disco de la planta donde está la bola (en la
##      nave, del de la nave; en el ábside, del del ábside), y la tira dibujada
##      empieza ahí. Con `disco = false`, no sale del disco.
##      5b. Si el disco de la planta de la bola no está en pantalla y el otro sí
##      (bola abajo y vista ÁBSIDE; bola arriba y vista CENITAL), sale del otro.
##   6. LA CAMPANILLA: con `[sala] campanilla = false` no está a la vista ni
##      suelta chispas; con `true`, sí.
##   7. SIN NOCHE (como en `ver_sala --sin-noche`), ningún disco y ningún error.
##   8. LA SOMBRA DE LA BOLA: el sombreador sabe dónde está la bola (y que no hay
##      más), y en la pantalla la luz del disco alrededor de la bola baja con la
##      sombra puesta frente al cuadro de al lado sin ella.
##   9. LA CAMPANA GRANDE Y EL RÓTULO (`[sala] campana_grande` y
##      `rotulo_campana`): con 2 (o sin la clave) la campana grande se dibuja, se
##      ladea armada y enciende sus cenefas, como siempre; con 1 sigue a la vista,
##      quieta, oscura y sin luz; con 0 no se dibuja, y la viga se queda. Con 1 y
##      con 0 el oro no sale de ella; con 1, mirando al ábside, tampoco quedan sus
##      cenefas flotando. El rótulo, solo con true y con disco: dos, junto a sus
##      discos y fuera de ellos, a ras de suelo; de serie, ni se crea.
##  10. LO QUE SE VE DE LAS MEJORAS (`mundo/mejoras.gd`): apagadas, ni un nodo y
##      el motor dibuja lo mismo; encendidas (estado puesto a mano), los sitios
##      de la oferta, las fichas junto a la vela, los braseros, los huecos de las
##      lápidas y el goterón (ver `_mejoras_encendidas`). Con `--capturas=CARPETA`
##      saca una foto de cada estado.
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
## El radio del disco de la nave en el mundo (66 px de mesa), y lo que tiene que
## subir como poco la luz media del suelo dentro de él, vacío, sobre la de sin disco.
const RADIO_NAVE_MUNDO := 0.66
const LUZ_VACIO_MIN := 0.01
## Armada, en lo alto del latido: la fracción del cuadrado de dentro del disco a
## 245 o más (antes de arreglarlo salía casi entero), y la desviación de la
## claridad ahí dentro que dice que se ve dibujo (quemado, 0,02).
const QUEMADO_MAX := 0.20
const DIBUJO_MIN := 0.05
## La sombra de la bola: dónde se pone la bola (dentro del disco de la nave), y
## lo que tiene que bajar como poco la luz media del aro de 1,3 a 2 radios de
## bola en pantalla (en claridad 0..1), con la sombra frente a sin ella.
const BOLA_EN_DISCO := Vector2(200.0, 1148.0)
const SOMBRA_MIN := 0.05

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
## Hubo un `--sustituir=` que no se sabe usar: la sonda para en rojo sin abrir la escena.
var _sustituir_mal := false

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
		var ruta := par.substr(0, corte) if corte > 0 else ""
		var copia := par.substr(corte + 1) if corte > 0 else ""
		# Lo que no se sabe usar (sin «res://…=», el formato de la sonda de la escena; un
		# guion del repo que no existe; una copia que no existe) para en rojo: si no, se
		# probaría el juego de verdad creyendo que es la copia rota.
		if not ruta.begins_with("res://") or not FileAccess.file_exists(ruta) or not FileAccess.file_exists(copia):
			print("FALLO: no sé qué sustituir: «%s» (aquí va --sustituir=res://ruta.gd=RUTA de una copia que exista)" % a)
			_n += 1
			_f += 1
			_sustituir_mal = true
			continue
		var res := load(copia)
		if res == null:
			print("FALLO: no carga la copia %s" % copia)
			_f += 1
			continue
		res.take_over_path(ruta)
		print("sonda_disco: %s → %s" % [ruta, copia])

func _correr() -> void:
	_sustituir()
	if _sustituir_mal:
		print("sonda_disco: %d comprobaciones, %d fallos" % [_n, _f])
		quit(1)
		return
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
	# Las dos opciones de la campana llegan del numeros.cfg DE VERDAD a la escena, con
	# su valor de serie escrito aquí a mano: si alguien prueba otro valor en el fichero y
	# se olvida de devolverlo, esto lo avisa.
	var grande_de_verdad: float = mn.numero("sala", "campana_grande", -1.0)
	_comprobar("(1) numero() lee los de verdad: numeros.cfg trae campana_grande = 2", grande_de_verdad == 2.0,
		"salió %.2f" % grande_de_verdad)
	_comprobar("(1) interruptor() lee los de verdad: numeros.cfg trae rotulo_campana = false",
		not mn.interruptor("sala", "rotulo_campana", true))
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

	# ---- 2b. SE VE DE VERDAD: lo que dicen los números tiene que salir en la
	# pantalla. Se mira la luz del suelo dentro del disco de la nave (la vista de
	# jugar, la bola fuera de él) con los discos puestos y, en el cuadro de al lado,
	# escondidos: lo que suben es lo que pone el disco (las llamas de la sala
	# parpadean, y de un cuadro al siguiente casi nada). Vacío, algo; armado, mucho más.
	var vacio: Vector2 = await _aporte_del_disco(nave, abside)
	_campana(1.0, true)
	await _segundos(1.0)
	var armado: Vector2 = await _aporte_del_disco(nave, abside)
	# ---- 2c. ARMADA NO SE QUEMA (en lo alto del latido).
	await _esperar_cresta()
	var cresta: Dictionary = await _cuadro_del_disco(nave.global_position)
	print("sonda_disco: armada en la cresta (latido %.2f) · media %.3f · a 245 o más %.1f %% · desviación %.3f" % [
		_param("latido"), float(cresta["media"]), 100.0 * float(cresta["quemado"]), float(cresta["desv"])])
	_comprobar("(2c) armada, en lo alto del latido, no se quema en blanco",
		float(cresta["quemado"]) <= QUEMADO_MAX, "%.1f %% a 245 o más" % (100.0 * float(cresta["quemado"])))
	_comprobar("(2c) armada, en lo alto del latido, se sigue viendo dibujo",
		float(cresta["desv"]) >= DIBUJO_MIN, "desviación %.3f" % float(cresta["desv"]))
	_campana(0.0, false)
	await _segundos(1.5)
	print("sonda_disco: luz del suelo dentro del disco (con / sin) · vacío %.3f / %.3f · armado %.3f / %.3f" % [
		vacio.x, vacio.y, armado.x, armado.y])
	_comprobar("(2b) vacío, el disco se ve: el suelo luce más con él que sin él",
		vacio.x - vacio.y > LUZ_VACIO_MIN, "%.3f / %.3f" % [vacio.x, vacio.y])
	_comprobar("(2b) armado luce mucho más que vacío",
		armado.x - armado.y > 3.0 * maxf(vacio.x - vacio.y, LUZ_VACIO_MIN),
		"armado %.3f / %.3f · vacío %.3f / %.3f" % [armado.x, armado.y, vacio.x, vacio.y])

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
	# La vela se apaga justo tras un toque: la noche TERMINADA ya no avanza y
	# «sonando» se queda a medias. El rescoldo no puede quedarse encendido: se apaga solo.
	_campana(0.0, false, r.sonando_tiempo * 0.99)
	mn.toque(15.0)
	r.terminada = true
	await _segundos(6.0)
	_comprobar("(3) con la noche terminada y «sonando» a medias, el rescoldo llega a 0",
		float(_estado()["rescoldo"]) < 0.01, str(_estado()["rescoldo"]))
	r.terminada = false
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
	# ---- 5b. EL OTRO DISCO: el de la planta de la bola fuera de la pantalla y el
	# otro dentro. La vista se pone a mano (la sonda no empieza la noche).
	var vista_antes: int = inst.vista
	for caso: Array in [["nave", "ABSIDE"], ["abside", "CENITAL"]]:
		sitio = BOLA_NAVE if caso[0] == "nave" else BOLA_ABSIDE
		if caso[1] == "ABSIDE":
			inst.vista = inst.VISTAS.size() - 1
			inst._camara_grande.fija = true
		else:
			inst._camara_grande.fija = false
			inst.vista = inst.VISTAS.find(caso[1])
		_campana(1.0, true)
		await _segundos(2.0)
		var suyo: MeshInstance3D = nave if caso[0] == "nave" else abside
		var otro: MeshInstance3D = abside if caso[0] == "nave" else nave
		var cam5: Camera3D = cand.get("_cam")
		var vale: bool = cam5 != null and not cam5.is_position_in_frustum(suyo.global_position) \
			and cam5.is_position_in_frustum(otro.global_position)
		_comprobar("(5b) bola en %s, vista %s: su disco fuera de la pantalla y el otro dentro" % caso,
			vale, "¿ha cambiado la cámara de esa vista?")
		_campana(0.0, false, r.sonando_tiempo)
		mn.toque(15.0)
		await _cuadros(1)
		var o5: Vector3 = cand.get("_jiron_origen")
		var pt: Vector3 = disco.call("punto_jiron_otro")
		_comprobar("(5b) bola en %s, vista %s: hay trazo y sale del otro disco" % caso,
			float(cand.get("_jiron_t")) >= 0.0 and bool(cand.get("_jiron_de_campana"))
			and Vector2(o5.x, o5.z).distance_to(Vector2(otro.global_position.x, otro.global_position.z)) < 0.001
			and o5.distance_to(pt) < 0.001,
			"jiron_t %.2f · origen %s · otro disco %s" % [float(cand.get("_jiron_t")), str(o5), str(otro.global_position)])
		await _segundos(0.1)
		var cola5 := _cola_del_jiron(cand)
		_comprobar("(5b) bola en %s, vista %s: la tira dibujada empieza en el otro disco" % caso,
			cola5.x < 1e5 and cola5.distance_to(pt) < 0.05, "%s / %s" % [str(cola5), str(pt)])
		_campana(0.0, false)
		await _segundos(1.5)
	inst._camara_grande.fija = false
	inst.vista = vista_antes
	await _segundos(1.0)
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

	# ---- 8. LA SOMBRA DE LA BOLA
	sitio = BOLA_EN_DISCO
	_campana(1.0, true)
	await _segundos(2.0)
	var mat8: ShaderMaterial = nave.material_override
	var p8: Vector3 = mn.posicion_bola(inst.mesa.bola_en_peligro())
	var u0: Vector3 = mat8.get_shader_parameter("bola0")
	# Donde el rayo de la cámara por el centro de la bola llega al suelo (y = 0).
	# La cámara es la que dibuja el mundo (la misma que mira el disco).
	var cam8: Camera3D = mn.get_viewport().get_camera_3d()
	_comprobar("(8) hay una cámara dibujando el mundo", cam8 != null)
	var ojo: Vector3 = cam8.global_position if cam8 != null else p8 + Vector3.UP
	var tras: Vector3 = ojo + (p8 - ojo) * (ojo.y / (ojo.y - p8.y))
	_comprobar("(8) el sombreador sabe dónde está la bola (donde tapa el suelo visto desde la cámara)",
		absf(u0.x - tras.x) < 0.005 and absf(u0.y - tras.z) < 0.005 and u0.z > 0.9,
		"%s / %s" % [str(u0), str(tras)])
	var otras := 0.0
	for k in [1, 2, 3]:
		otras += absf((mat8.get_shader_parameter("bola%d" % k) as Vector3).z)
	_comprobar("(8) con una sola bola, las otras tres no hacen sombra", otras < 0.001, "%.3f" % otras)
	var fuerza8: float = mat8.get_shader_parameter("sombra_fuerza")
	_comprobar("(8) la sombra está puesta", fuerza8 > 0.5, "%.2f" % fuerza8)
	var con_sombra := await _aro_de_la_bola(p8)
	mat8.set_shader_parameter("sombra_fuerza", 0.0)
	var sin_sombra := await _aro_de_la_bola(p8)
	mat8.set_shader_parameter("sombra_fuerza", fuerza8)
	print("sonda_disco: luz del disco alrededor de la bola, armada · con sombra %.3f · sin ella %.3f" % [con_sombra, sin_sombra])
	_comprobar("(8) en la pantalla, la sombra apaga la luz del disco alrededor de la bola",
		con_sombra >= 0.0 and sin_sombra - con_sombra > SOMBRA_MIN, "%.3f / %.3f" % [con_sombra, sin_sombra])
	_campana(0.0, false)
	sitio = BOLA_NAVE
	await _segundos(1.0)

	# ---- 9. LA CAMPANA GRANDE Y EL RÓTULO
	await _campana_grande_y_rotulo()

	# ---- 7. SIN NOCHE
	mn.noche = null
	await _segundos(0.5)
	_comprobar("(7) sin noche no se ve ningún disco", int(disco.call("visibles")) == 0)
	var rot7: Object = mn.get("_rotulo")
	falsos.tabla = {"sala.rotulo_campana": true}
	await _cuadros(2)
	_comprobar("(7) sin noche no se ve el rótulo, aunque esté puesto", rot7 != null and int(rot7.call("visibles")) == 0)
	falsos.tabla = {}
	mn.noche = r
	await _segundos(0.5)
	_comprobar("(7) con la noche de vuelta, los dos", int(disco.call("visibles")) == 2)

	# ---- 10. LAS MEJORAS: apagadas (aún no se han encendido en toda la sonda; va
	# al final para no mover los tiempos de lo de arriba) y luego encendidas, con un
	# estado puesto a mano.
	await _mejoras_apagadas()
	await _mejoras_encendidas()
	mn.numeros = buenos
	_acabar()

# ------------------------------------------------------------ (10) LAS MEJORAS
#
## (10) Lo que se ve de las mejoras (`mundo/mejoras.gd`). Apagadas (`noche.mejoras`
## null, lo de serie): el módulo no ha creado ni un nodo, no cuenta ninguna llamada
## de dibujo y el motor dibuja lo mismo con él que sin él. Encendidas, con un
## estado puesto a mano (un `mejoras_noche.gd` de verdad, con sus variables
## escritas aquí): luz en los sitios encendidos y en ninguno más; la ficha de cada
## mejora cogida junto a la vela, dentro de la pantalla y sin tapar el cirio ni
## la bola; los braseros de la nave según la cuenta de seguidos; el hueco de cada
## lápida tumbada; el goterón que sube por el cirio. Lo esperado va escrito a mano.
## Con `--capturas=CARPETA`, saca una foto de cada estado.
const RUTA_MEJORAS_NOCHE := "res://cripta3d/una_noche/mejoras_noche.gd"
## Los colores de cada mejora, escritos a mano (los de `mundo/mejoras.gd`).
const COLOR_MEJORA := {
	"braseros": Vector3(1.0, 0.10, 0.22),
	"lapidas": Vector3(0.20, 1.0, 0.52),
	"vela": Vector3(0.62, 0.42, 1.0),
}
## Las medidas del candelero escritas a mano: el radio del plato (lo más ancho
## del cirio) y el alto del plato, en sus unidades.
const PLATO_R := 0.063
const PLATO_Y := 0.20

func _mejoras_apagadas() -> void:
	var mej: Object = mn.get("_mejoras")
	_comprobar("(10) hay módulo «mejoras»", mej != null and mej.has_method("creados"))
	if mej == null:
		return
	_comprobar("(10) apagadas: las reglas no tienen mejoras (numeros.cfg trae encendidas = false)",
		r.get("mejoras") == null, str(r.get("mejoras")))
	# Que la escena se asiente (lo que se enciende o se va en los primeros segundos).
	await _segundos(3.0)
	# Lo que se dibuja: las piezas visibles de la escena (cada una, sus llamadas). Las
	# del motor se imprimen para mirarlas, pero bailan de un cuadro a otro (llamas).
	var con: Array[int] = []
	var geo_con := -1
	for _k in 12:
		await _cuadros(1)
		con.append(_llamadas_motor())
		geo_con = _geometrias(root)
	# El mismo mundo sin el módulo (no se le llama): lo que se dibujaría sin él.
	mn.set("_mejoras", null)
	var sin: Array[int] = []
	var geo_sin := -1
	for _k in 12:
		await _cuadros(1)
		sin.append(_llamadas_motor())
		geo_sin = _geometrias(root)
	mn.set("_mejoras", mej)
	# Y otra vez con él: si cambia algo con el paso del tiempo, se ve aquí.
	var geo_otra := -1
	for _k in 12:
		await _cuadros(1)
		geo_otra = _geometrias(root)
	con.sort()
	sin.sort()
	print("sonda_disco: (10) apagadas · piezas visibles con el módulo %d, sin él %d · llamadas del motor (bailan) con %s · sin %s" % [
		geo_con, geo_sin, str(con), str(sin)])
	_comprobar("(10) apagadas: el módulo no ha creado ni un nodo", int(mej.call("creados")) == 0,
		"%d" % int(mej.call("creados")))
	_comprobar("(10) apagadas: en la escena no hay ni un nodo de las mejoras (ninguno se llama «Mejora…»)",
		_de_mejoras(root) == 0, "%d" % _de_mejoras(root))
	_comprobar("(10) apagadas: el módulo no cuenta ninguna llamada de dibujo",
		int((mej.call("contar") as Dictionary)["llamadas"]) == 0)
	# (Lo que dibuja el motor con el módulo y sin él se imprime arriba para mirarlo; no
	# es comprobación: el módulo existe desde que se monta la escena, y lo que hubiera
	# creado al montar saldría igual en los dos lados. Lo vigilan las tres de arriba.)
	if geo_con != geo_sin or geo_sin != geo_otra:
		print("sonda_disco: (10) OJO: las piezas visibles cambian con el tiempo: %d / %d / %d" % [geo_con, geo_sin, geo_otra])

## Las piezas que se dibujan: cada GeometryInstance3D visible del árbol.
func _geometrias(n: Node) -> int:
	var k := 1 if (n is GeometryInstance3D and (n as GeometryInstance3D).is_visible_in_tree()) else 0
	for h in n.get_children():
		k += _geometrias(h)
	return k

## Los nodos del árbol cuyo nombre empieza por «Mejora».
func _de_mejoras(n: Node) -> int:
	var k := 1 if String(n.name).begins_with("Mejora") else 0
	for h in n.get_children():
		k += _de_mejoras(h)
	return k

func _nodos(n: Node) -> int:
	var k := 1
	for h in n.get_children():
		k += _nodos(h)
	return k

static func _llamadas_motor() -> int:
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)

func _carpeta_capturas() -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--capturas="):
			return a.trim_prefix("--capturas=")
	return ""

func _captura(nombre: String) -> void:
	var dir := _carpeta_capturas()
	if dir == "":
		return
	var f: Array = await _foto()
	if f[0] == null:
		return
	(f[0] as Image).save_png(dir.path_join(nombre + ".png"))

static func _color_de(mi: MeshInstance3D) -> Vector3:
	return (mi.material_override as ShaderMaterial).get_shader_parameter("color")

## La claridad media (0..1) de un cuadrado de la imagen alrededor de un punto del
## mundo, de `lado` unidades del mundo de ancho.
func _claridad(img: Image, cam: Camera3D, p: Vector3, lado: float) -> float:
	var c := _en_imagen(img, cam, p)
	var medio := maxi(int(c.distance_to(_en_imagen(img, cam, p + Vector3(lado * 0.5, 0.0, 0.0)))), 3)
	var suma := 0.0
	var n := 0
	for y in range(int(c.y) - medio, int(c.y) + medio + 1):
		for x in range(int(c.x) - medio, int(c.x) + medio + 1):
			if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
				suma += img.get_pixel(x, y).get_luminance()
				n += 1
	return suma / maxf(n, 1.0)

## Lo que suma a la imagen una luz del suelo: claridad con ella y, en el cuadro de
## al lado, escondida a mano.
func _aporte(mi: MeshInstance3D, lado: float) -> Vector2:
	var f: Array = await _foto()
	if f[0] == null:
		return Vector2(-1.0, -1.0)
	var con := _claridad(f[0], f[1], mi.global_position, lado)
	mi.visible = false
	var g: Array = await _foto()
	mi.visible = true
	var sin := _claridad(g[0], g[1], mi.global_position, lado)
	return Vector2(con, sin)

## Espera a que el latido de los sitios esté arriba.
func _cresta_sitios(nodos: Dictionary) -> void:
	var mat := ((nodos["coro"] as Array)[0] as MeshInstance3D).material_override as ShaderMaterial
	for _i in 200:
		await _cuadros(1)
		if float(mat.get_shader_parameter("fuerza")) > 1.5:
			return

func _mejoras_encendidas() -> void:
	var mej: Object = mn.get("_mejoras")
	if mej == null or not ResourceLoader.exists(RUTA_MEJORAS_NOCHE):
		_comprobar("(10) hay módulo «mejoras» y estado de las mejoras", false)
		return
	if not ("mejoras" in r):
		_comprobar("(10) las reglas tienen la variable «mejoras»", false)
		return
	var m: Object = (load(RUTA_MEJORAS_NOCHE) as GDScript).new()
	sitio = BOLA_NAVE
	falsos.tabla = {}
	_campana(0.0, false)
	r.mejoras = m
	await _segundos(0.5)
	_comprobar("(10) encendidas sin oferta: ninguna luz", (mej.call("sitios_vistos") as Dictionary).is_empty()
		and (mej.call("fichas_vistas") as Array).is_empty() and int(mej.call("huecos_vistos")) == 0
		and (mej.call("braseros_vistos") as Array).is_empty() and mej.call("goteron") == null,
		str(mej.call("sitios_vistos")))
	_comprobar("(10) las luces son lisas: sin sombra, fuera del reflejo",
		_todas_lisas(mej), "")

	# --- la oferta, con los tres sitios
	m.encendidos = {"coro": "braseros", "catacumba": "vela", "lapidas": "lapidas"}
	await _segundos(0.3)
	var vistos: Dictionary = mej.call("sitios_vistos")
	_comprobar("(10) oferta de tres: luz en el coro, en la catacumba y en las tres lápidas, y en nada más",
		vistos == {"coro": 1, "catacumba": 1, "lapidas": 3} and int(mej.call("huecos_vistos")) == 0
		and (mej.call("fichas_vistas") as Array).is_empty() and (mej.call("braseros_vistos") as Array).is_empty(),
		str(vistos))
	var nodos: Dictionary = mej.call("nodos_sitio")
	var colores_bien := true
	for s: String in ["coro", "catacumba", "lapidas"]:
		for mi: MeshInstance3D in nodos.get(s, []):
			if _color_de(mi) != COLOR_MEJORA[m.encendidos[s]]:
				colores_bien = false
	_comprobar("(10) cada sitio, del color de la mejora que ofrece", colores_bien)
	# Dónde: el aro del coro junto a la boca del raíl «estacion», el de la catacumba
	# junto a la de «gusano» (a menos de 60 px de mesa) y cada charco en su lápida.
	var cerca := true
	for par: Array in [["coro", "estacion"], ["catacumba", "gusano"]]:
		var aro: MeshInstance3D = (nodos[par[0]] as Array)[0]
		var boca := Vector2.ZERO
		for rr in inst.mesa.rampas:
			if rr.nombre == par[1]:
				boca = rr.puntos[0]
		var en := Vector2(aro.global_position.x, aro.global_position.z) / Nucleo.E
		if en.distance_to(boca) > 60.0:
			cerca = false
	var charcos: Array = nodos["lapidas"]
	for k in charcos.size():
		var c: Vector2 = inst.mesa.bancos[0][k].centro()
		var mi: MeshInstance3D = charcos[k]
		if Vector2(mi.global_position.x, mi.global_position.z).distance_to(c * Nucleo.E) > 0.02:
			cerca = false
	_comprobar("(10) cada luz en su sitio (junto a su boca, al pie de su lápida)", cerca)
	# Y salen en la pantalla: con la vista de jugar, cada una suma luz a la imagen.
	# (Se miran en lo alto del latido: el módulo pinta cada cuadro, así que para
	# quitarlas se cierra la oferta, no se esconden a mano.)
	var cam: Camera3D = mn.get("_candelero").get("_cam")
	var todas_se_ven := true
	var detalle := ""
	await _cresta_sitios(nodos)
	var foto_con: Array = await _foto()
	var oferta: Dictionary = m.encendidos
	m.encendidos = {}
	await _cuadros(1)
	var foto_sin: Array = await _foto()
	m.encendidos = oferta
	await _cuadros(1)
	for s: String in ["coro", "catacumba", "lapidas"]:
		for mi: MeshInstance3D in nodos[s]:
			var en_pantalla := cam != null and cam.is_position_in_frustum(mi.global_position)
			var lado := float((mi.mesh as PlaneMesh).size.x)
			var a := Vector2(_claridad(foto_con[0], foto_con[1], mi.global_position, lado),
				_claridad(foto_sin[0], foto_sin[1], mi.global_position, lado))
			detalle += "%s %.3f/%.3f · " % [s, a.x, a.y]
			if not en_pantalla or a.x - a.y < 0.02:
				todas_se_ven = false
	print("sonda_disco: (10) luz de cada sitio (con / sin) · " + detalle)
	_comprobar("(10) oferta: cada sitio encendido está en la pantalla y luce en ella", todas_se_ven, detalle)
	await _captura("01_oferta_tres_sitios")
	# Late despacio: cambia, y no a la vez que el disco armado.
	var lates: Array[float] = []
	for _k in 60:
		await _cuadros(2)
		lates.append(float(((nodos["coro"] as Array)[0].material_override as ShaderMaterial).get_shader_parameter("fuerza")))
	_comprobar("(10) los sitios laten", lates.max() - lates.min() > 0.3, "%.2f a %.2f" % [lates.min(), lates.max()])
	# Con la campana armada a la vez (las bocas arden en ascua): las luces siguen ahí
	# con su color, que no es el del ascua.
	_campana(1.0, true)
	await _segundos(1.5)
	vistos = mej.call("sitios_vistos")
	_comprobar("(10) oferta y campana armada: siguen los tres sitios, con su color",
		vistos == {"coro": 1, "catacumba": 1, "lapidas": 3}
		and _color_de((nodos["coro"] as Array)[0]) == COLOR_MEJORA["braseros"], str(vistos))
	await _captura("02_oferta_y_campana_armada")
	_campana(0.0, false)
	await _segundos(1.0)
	# Oferta de uno: solo ese sitio.
	m.encendidos = {"catacumba": "vela"}
	await _cuadros(2)
	vistos = mej.call("sitios_vistos")
	_comprobar("(10) oferta de uno: solo la catacumba", vistos == {"catacumba": 1}, str(vistos))
	m.encendidos = {}
	await _cuadros(2)
	_comprobar("(10) sin oferta: ningún sitio", (mej.call("sitios_vistos") as Dictionary).is_empty())

	# --- las mejoras cogidas, junto a la vela
	var cand: Object = mn.get("_candelero")
	var caja: Rect2 = mn.candelero_en_pantalla()
	for cuantas in [1, 2, 3]:
		var lista: Array[String] = []
		for k in cuantas:
			lista.append(["braseros", "vela", "lapidas"][k])
		m.cogidas = lista
		await _cuadros(3)
		var fichas: Array = mej.call("fichas_vistas")
		_comprobar("(10) con %d cogidas, %d fichas" % [cuantas, cuantas], fichas.size() == cuantas, "%d" % fichas.size())
		var bien: bool = fichas.size() == cuantas
		var det := ""
		var x_antes := -1.0
		var bola_px := cam.unproject_position(mn.posicion_bola(inst.mesa.bola_en_peligro())) if cam != null else Vector2(-1e6, -1e6)
		var tam_px := cam.get_viewport().get_visible_rect().size if cam != null else Vector2.ONE
		for k in fichas.size():
			var fi: MeshInstance3D = fichas[k]
			# En el marco del candelero: a la derecha del plato, por encima de él.
			var local := fi.position
			var medio := float((fi.mesh as QuadMesh).size.x) * 0.5
			var px := cam.unproject_position(fi.global_position) if cam != null else Vector2(-1.0, -1.0)
			var fr := px / tam_px
			det += "ficha %d: marco (%.3f, %.3f) · pantalla (%.3f, %.3f) · " % [k, local.x, local.y, fr.x, fr.y]
			if local.x - medio <= PLATO_R or local.y - medio <= PLATO_Y:
				bien = false
			if fr.x < 0.0 or fr.x > 1.0 or fr.y < 0.0 or fr.y > 1.0 or not caja.grow(0.002).has_point(fr):
				bien = false
			if px.distance_to(bola_px) < 0.1 * tam_px.y:
				bien = false
			if px.x <= x_antes:
				bien = false
			x_antes = px.x
			if _color_de(fi) != COLOR_MEJORA[lista[k]]:
				bien = false
		print("sonda_disco: (10) %s" % det)
		_comprobar("(10) con %d cogidas: en fila (la más antigua a la izquierda), de su color, dentro de la pantalla y de la caja del candelero, sin tapar el cirio ni la bola" % cuantas,
			bien, det)
		await _captura("03_cogidas_%d" % cuantas)
	_comprobar("(10) las fichas van colgadas del candelero (se mueven con él)",
		(mej.call("fichas_vistas") as Array).size() == 3
		and ((mej.call("fichas_vistas") as Array)[0] as Node).get_parent() == (cand.get("_mios") as Array)[0])
	# (La escena vuelve a enseñar el candelero cada cuadro: se mira en el mismo.)
	mn.ver_candelero(false)
	var escondidas: bool = (mej.call("fichas_vistas") as Array).is_empty()
	mn.ver_candelero(true)
	_comprobar("(10) con el candelero escondido, las fichas tampoco se ven", escondidas)
	await _cuadros(2)

	# --- los braseros de la nave, según la cuenta de seguidos
	m.cogidas = _lista(["braseros"])
	var piezas: Object = mn.modulo("piezas")
	var brs: Array = []
	for s: Dictionary in piezas.get("_braseros"):
		if (s["centro"] as Vector2).y > 570.0:
			brs.append(s)
	_comprobar("(10) hay tres braseros en la nave", brs.size() == 3, "%d" % brs.size())
	var colores: Array[Vector3] = []
	var energias: Array[float] = []
	for racha in [0, 3, 9]:
		m.racha_braseros = racha
		await _cuadros(3)
		var bv: Array = mej.call("braseros_vistos")
		var energia := 0.0
		for s: Dictionary in brs:
			energia = maxf(energia, float((s["ascua"] as ShaderMaterial).get_shader_parameter("energia")))
		print("sonda_disco: (10) braseros con %d seguidos · luces %d · ascua %.2f" % [racha, bv.size(), energia])
		energias.append(energia)
		if racha == 0:
			# La bola está clavada: ningún golpe, el ascua en reposo (2,4).
			_comprobar("(10) braseros con 0 seguidos: nada encendido y el ascua en reposo",
				bv.is_empty() and absf(energia - 2.4) < 0.01, "%d luces · ascua %.2f" % [bv.size(), energia])
		else:
			_comprobar("(10) braseros con %d seguidos: los tres encendidos, y el ascua más fuerte" % racha,
				bv.size() == 3 and energia > energias[energias.size() - 2] + 1.0,
				"%d luces · ascua %s" % [bv.size(), str(energias)])
			colores.append(_color_de(bv[0]))
		await _captura("04_braseros_%d_seguidos" % racha)
	_comprobar("(10) con 9 seguidos, más blanco que con 3 (más azul y verde en su color)",
		colores.size() == 2 and colores[1].y > colores[0].y + 0.2 and colores[1].z > colores[0].z + 0.2,
		str(colores))
	m.racha_braseros = 0
	await _cuadros(2)
	_comprobar("(10) braseros: al tocar pala (cuenta a 0) se apagan", (mej.call("braseros_vistos") as Array).is_empty())
	m.cogidas = _lista([])
	m.racha_braseros = 6
	await _cuadros(2)
	_comprobar("(10) braseros: sin la mejora, la cuenta no enciende nada", (mej.call("braseros_vistos") as Array).is_empty())
	m.racha_braseros = 0

	# --- los huecos de las lápidas tumbadas
	var lapidas: Array = inst.mesa.bancos[0]
	lapidas[0].activo = false
	lapidas[2].activo = false
	await _cuadros(2)
	_comprobar("(10) huecos: sin la mejora de las lápidas, ninguno", int(mej.call("huecos_vistos")) == 0)
	m.cogidas = _lista(["lapidas"])
	await _segundos(0.6)
	_comprobar("(10) huecos: con la mejora, uno por lápida tumbada (dos de tres)", int(mej.call("huecos_vistos")) == 2,
		"%d" % int(mej.call("huecos_vistos")))
	await _captura("05_huecos_dos_lapidas")
	lapidas[0].activo = true
	lapidas[2].activo = true
	await _cuadros(2)
	_comprobar("(10) huecos: levantadas, ninguno", int(mej.call("huecos_vistos")) == 0)

	# --- el goterón
	m.cogidas = _lista(["vela"])
	await _cuadros(2)
	_comprobar("(10) goterón: no hay sin que una fila dé vela", mej.call("goteron") == null)
	m.velas_dadas += 1
	await _segundos(0.25)
	var g1: MeshInstance3D = mej.call("goteron")
	var y1 := g1.position.y if g1 != null else -1.0
	await _segundos(0.35)
	var g2: MeshInstance3D = mej.call("goteron")
	var y2 := g2.position.y if g2 != null else -1.0
	await _captura("06_goteron_a_medio_subir")
	_comprobar("(10) goterón: sale al dar vela una fila y sube por el cirio, por encima del plato",
		g1 != null and g2 != null and y2 > y1 + 0.02 and y1 > PLATO_Y and g1.get_parent() == (cand.get("_mios") as Array)[0]
		and _color_de(g1) == COLOR_MEJORA["vela"], "%.3f → %.3f" % [y1, y2])
	await _segundos(1.5)
	_comprobar("(10) goterón: acaba y se va", mej.call("goteron") == null)

	# --- y al apagarlas otra vez, nada a la vista
	m.encendidos = {"coro": "braseros", "lapidas": "lapidas"}
	m.cogidas = _lista(["vela", "braseros"])
	m.racha_braseros = 4
	await _cuadros(2)
	r.mejoras = null
	await _cuadros(2)
	_comprobar("(10) apagadas otra vez: ninguna luz de las mejoras a la vista",
		int((mej.call("contar") as Dictionary)["llamadas"]) == 0, str(mej.call("contar")))

static func _lista(a: Array) -> Array[String]:
	var l: Array[String] = []
	for x in a:
		l.append(str(x))
	return l

func _todas_lisas(mej: Object) -> bool:
	for gi: GeometryInstance3D in mej.get("_mios"):
		if gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or gi.layers != Nucleo.CAPA_SIN_REFLEJO:
			return false
		if gi.get_child_count() > 0:
			return false
	return true

## (9) `[sala] campana_grande` (2 entera, 1 apagada, 0 fuera) y `[sala]
## rotulo_campana`. Con la campana ARMADA, que es cuando la entera se ladea, tiembla
## y enciende sus cenefas. Lo esperado va escrito a mano.
const TINTE_APAGADA_ESPERADO := Color(0.32, 0.30, 0.28)
## El tinte del bronce de la campana entera, escrito a mano: `mundo/atrezzo.gd` hace el
## bronce sin tinte, y la biblioteca de materiales le pone el blanco (no lo cambia).
const TINTE_ENTERA_ESPERADO := Color(1.0, 1.0, 1.0)
const LADEO_ARMADA_ESPERADO := 0.30

func _campana_grande_y_rotulo() -> void:
	var at: Object = mn.modulo("atrezzo")
	var rot: Object = mn.get("_rotulo")
	_comprobar("(9) el atrezzo sabe enseñar la campana a tres niveles",
		at != null and at.has_method("nivel_campana") and at.has_method("campana_luce"))
	_comprobar("(9) hay módulo «rotulo»", rot != null and rot.has_method("visibles"))
	if at == null or not at.has_method("nivel_campana") or rot == null:
		return
	var campana: Node3D = at.get("_campana")
	var bronce: ShaderMaterial = at.get("_bronce")
	var malla: MeshInstance3D = at.get("_bronce_malla")
	var brasas: Array = at.get("_brasas_campana")
	var viga: Node3D = (at.get("_piezas_campana") as Array)[0]
	var tinte_serie: Variant = bronce.get_shader_parameter("tinte") if bronce != null else null
	sitio = BOLA_NAVE
	falsos.tabla = {}
	_campana(1.0, true)
	await _segundos(2.0)
	# --- 2, lo de serie (sin la clave): como siempre
	var energia2 := 0.0
	for sm: ShaderMaterial in brasas:
		energia2 = maxf(energia2, float(sm.get_shader_parameter("energia")))
	_comprobar("(9) sin la clave, la campana grande está entera (nivel 2)", int(at.call("nivel_campana")) == 2
		and bool(at.call("campana_luce")))
	_comprobar("(9) entera: se dibuja (la campana y la viga, si la vista no las aparta)",
		campana.visible and malla.is_visible_in_tree() == viga.visible and viga.visible != bool(at.get("_desde_arriba")))
	_comprobar("(9) entera y armada: se ladea y enciende sus cenefas",
		absf(campana.rotation.z - LADEO_ARMADA_ESPERADO) < 0.08 and energia2 > 0.4,
		"ladeo %.3f · energía %.2f" % [campana.rotation.z, energia2])
	_comprobar("(9) entera: el bronce lleva su tinte de siempre", bronce != null
		and bronce.get_shader_parameter("tinte") == tinte_serie and tinte_serie == TINTE_ENTERA_ESPERADO
		and tinte_serie != TINTE_APAGADA_ESPERADO, "tinte %s" % str(tinte_serie))
	_comprobar("(9) con rotulo_campana sin poner, no se ve ningún rótulo", int(rot.call("visibles")) == 0)
	# --- 1, apagada: sigue, quieta, sin luz
	falsos.tabla = {"sala.campana_grande": 1.0}
	await _segundos(1.0)
	var energia1 := 0.0
	for sm: ShaderMaterial in brasas:
		energia1 = maxf(energia1, float(sm.get_shader_parameter("energia")))
	_comprobar("(9) con 1, el atrezzo lo sabe", int(at.call("nivel_campana")) == 1 and not bool(at.call("campana_luce")))
	_comprobar("(9) apagada: sigue en su sitio, a la vista", campana.visible and malla.is_visible_in_tree() == viga.visible)
	_comprobar("(9) apagada y armada: quieta, a plomo (no se ladea ni tiembla)",
		absf(campana.rotation.z) < 0.0001 and absf(campana.position.x) < 0.0001, "%.4f" % campana.rotation.z)
	_comprobar("(9) apagada: las cenefas sin luz", energia1 < 0.0001, "%.3f" % energia1)
	_comprobar("(9) apagada: el bronce oscuro y sin emisión", bronce.get_shader_parameter("tinte") == TINTE_APAGADA_ESPERADO
		and float(bronce.get_shader_parameter("emision")) < 0.0001)
	# Y al tocar, quieta igual (el péndulo sigue por dentro, pero no se ve).
	_campana(0.0, false, r.sonando_tiempo)
	await _segundos(0.6)
	_comprobar("(9) apagada y tocando: no voltea", absf(campana.rotation.z) < 0.0001, "%.4f" % campana.rotation.z)
	# El golpe del badajo, a mano: apagada no echa ni destello ni onda (el de siempre
	# pone `_destello` lo primero); entera, sí.
	for nivel_b: float in [1.0, 2.0]:
		falsos.tabla = {"sala.campana_grande": nivel_b}
		await _cuadros(1)
		at.set("_destello", 0.0)
		at.call("_golpe_badajo", 2.0)
		var destello := float(at.get("_destello"))
		_comprobar("(9) con %d, el golpe del badajo %s" % [int(nivel_b), "echa su destello" if nivel_b > 1.5 else "no echa destello ni onda"],
			(destello > 0.1) == (nivel_b > 1.5), "%.2f" % destello)
	falsos.tabla = {"sala.campana_grande": 1.0}
	_campana(0.0, false)
	await _segundos(0.5)
	# --- 0, fuera: no se dibuja; la viga se queda
	falsos.tabla = {"sala.campana_grande": 0.0}
	_campana(1.0, true)
	await _segundos(1.0)
	_comprobar("(9) con 0, el atrezzo lo sabe", int(at.call("nivel_campana")) == 0 and not bool(at.call("campana_luce")))
	_comprobar("(9) fuera: la campana no se dibuja (ni el bronce, ni las cenefas)",
		not campana.visible and not malla.is_visible_in_tree()
		and not (at.get("_cenefas") as Array)[0].is_visible_in_tree())
	_comprobar("(9) fuera: la viga se queda (de ella cuelgan los tirantes)", viga.visible != bool(at.get("_desde_arriba")))
	var res9: Object = _resplandor()
	falsos.tabla = {"sala.campana_grande": 0.0, "sala.disco": false}
	await _segundos(2.0)
	_comprobar("(9) fuera y sin disco: el resplandor viejo tampoco se enciende",
		res9 == null or not (res9 as GeometryInstance3D).visible)
	# Sin disco, el oro que corre a la vela no sale de la campana grande si no luce.
	var cand9: Object = mn.get("_candelero")
	for nivel: float in [1.0, 0.0]:
		falsos.tabla = {"sala.campana_grande": nivel, "sala.disco": false}
		_campana(0.0, false, r.sonando_tiempo)
		mn.toque(15.0)
		await _cuadros(1)
		var o9: Vector3 = cand9.get("_jiron_origen")
		_comprobar("(9) con %d y sin disco, el oro no sale de la campana grande" % int(nivel),
			float(cand9.get("_jiron_t")) < 0.0 or not bool(cand9.get("_jiron_de_campana"))
			or o9.distance_to(BOCA_CAMPANA) > 0.001, str(o9))
		_campana(0.0, false)
		await _segundos(0.5)
	# El tañido (el aro dorado que nace bajo la campana grande al tocar): con 1 y con
	# 0 no sale; con 2, sí.
	var ef: Object = mn.modulo("efectos")
	for nivel_t: float in [1.0, 0.0, 2.0]:
		falsos.tabla = {"sala.campana_grande": nivel_t}
		await _segundos(0.5)
		var antes_t := float(ef.get("_ultimo_tanido"))
		ef.call("tanido")
		var sale := float(ef.get("_ultimo_tanido")) != antes_t
		_comprobar("(9) con %d, el tañido de la campana grande %s" % [int(nivel_t), "sale" if nivel_t > 1.5 else "no sale"],
			sale == (nivel_t > 1.5), "salió %s" % str(sale))
	# --- mirando al ábside (la bola arriba), la campana armada: el de siempre esconde
	# la campana y deja las cenefas porque dicen algo. Con 2 se ven; con 1, apagadas,
	# no: serían tres aros oscuros flotando sin campana.
	sitio = BOLA_ABSIDE
	var cenefas9: Array = at.get("_cenefas")
	for nivel_a: float in [2.0, 1.0]:
		falsos.tabla = {"sala.campana_grande": nivel_a}
		_campana(1.0, true)
		await _segundos(3.0)
		var a_la_vista := 0
		for cen: MeshInstance3D in cenefas9:
			if cen.is_visible_in_tree():
				a_la_vista += 1
		var arriba9 := bool(at.get("_desde_arriba"))
		if nivel_a > 1.5:
			_comprobar("(9) con 2, mirando al ábside y armada, las tres cenefas se ven sin la campana",
				arriba9 and a_la_vista == 3 and not malla.is_visible_in_tree(), "arriba %s · cenefas %d" % [str(arriba9), a_la_vista])
		else:
			_comprobar("(9) con 1, mirando al ábside y armada, no queda ninguna cenefa flotando",
				arriba9 and a_la_vista == 0, "arriba %s · cenefas %d" % [str(arriba9), a_la_vista])
	_campana(0.0, false)
	sitio = BOLA_NAVE
	falsos.tabla = {}
	await _segundos(3.0)
	# --- el rótulo
	_comprobar("(9) de serie no se crea ningún letrero (ni se carga la letra)", int(rot.call("creados")) == 0,
		"%d" % int(rot.call("creados")))
	falsos.tabla = {"sala.rotulo_campana": true, "sala.disco": false}
	await _cuadros(2)
	_comprobar("(9) sin disco no hay rótulo, aunque esté puesto", int(rot.call("visibles")) == 0)
	falsos.tabla = {"sala.rotulo_campana": true}
	await _cuadros(2)
	_comprobar("(9) con rotulo_campana = true se ven los dos rótulos", int(rot.call("visibles")) == 2
		and int(rot.call("creados")) == 2)
	var nave9: MeshInstance3D = disco.get("_nave")
	var abside9: MeshInstance3D = disco.get("_abside")
	var rn: Label3D = rot.get("_nave")
	var ra: Label3D = rot.get("_abside")
	_comprobar("(9) el rótulo dice CAMPANA, a ras de suelo, fuera del reflejo y por debajo del disco",
		rn.text == "CAMPANA" and ra.text == "CAMPANA" and rn.layers == Nucleo.CAPA_SIN_REFLEJO
		and ra.layers == Nucleo.CAPA_SIN_REFLEJO and rn.global_position.y < nave9.global_position.y
		and ra.global_position.y < abside9.global_position.y and absf(rn.global_position.y) < 0.03)
	# Junto a su disco y fuera de él: a menos de 1,4 unidades del centro, y más allá del radio.
	var dn := Vector2(rn.global_position.x - nave9.global_position.x, rn.global_position.z - nave9.global_position.z).length()
	var da := Vector2(ra.global_position.x - abside9.global_position.x, ra.global_position.z - abside9.global_position.z).length()
	_comprobar("(9) cada rótulo, junto a su disco y fuera de él", dn > 0.66 and dn < 1.4 and da > 0.38 and da < 1.0,
		"nave %.2f · ábside %.2f" % [dn, da])
	_comprobar("(9) tumbado en el suelo, mirando arriba",
		(rn.global_transform.basis.z).dot(Vector3.UP) > 0.99 and (ra.global_transform.basis.z).dot(Vector3.UP) > 0.99)
	falsos.tabla = {}
	_campana(1.0, true)
	await _cuadros(2)
	_comprobar("(9) al quitarlo, no se ve ningún rótulo", int(rot.call("visibles")) == 0)
	await _segundos(2.0)
	# Viene de tocar quieta: el péndulo, que seguía por dentro, aún no ha parado.
	# Basta con que se vuelva a mover.
	_comprobar("(9) y al volver a 2, la campana entera otra vez: se dibuja, se mueve y su tinte es el de siempre",
		campana.visible and absf(campana.rotation.z) > 0.02
		and bronce.get_shader_parameter("tinte") == tinte_serie, "%.3f" % campana.rotation.z)
	_campana(0.0, false)
	await _segundos(1.0)

## La luz del suelo dentro del disco de la nave con los dos discos a la vista (x)
## y, en el cuadro siguiente, escondidos a mano (y). Se dejan como estaban.
func _aporte_del_disco(nave: MeshInstance3D, abside: MeshInstance3D) -> Vector2:
	var con: float = await _luz_del_disco(nave.global_position)
	var v_nave := nave.visible
	var v_abside := abside.visible
	nave.visible = false
	abside.visible = false
	var escondidos: float = await _luz_del_disco(nave.global_position)
	nave.visible = v_nave
	abside.visible = v_abside
	return Vector2(con, escondidos)

## La luz media (0..1) del suelo en un cuadrado dentro del disco (medio radio a
## cada lado del centro), en la imagen que se acaba de dibujar.
func _luz_del_disco(centro: Vector3) -> float:
	# La sonda no empieza la noche (eso grabaría una partida): la portada sigue
	# delante y oscurece la mesa. Se aparta lo que pinta la pantalla mientras se
	# mira, y se vuelve a poner.
	var pantalla: CanvasItem = inst.get("_vista") as CanvasItem
	var se_veia := pantalla != null and pantalla.visible
	if pantalla != null:
		pantalla.visible = false
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if pantalla != null:
		pantalla.visible = se_veia
	# La cámara de jugar (la misma de la que cuelga el candelero).
	var cam: Camera3D = mn.get("_candelero").get("_cam") if mn.get("_candelero") != null else null
	if img == null or cam == null or cam.is_position_behind(centro):
		return -1.0
	# `unproject_position` da el punto en el tamaño visible de SU visor, que no es
	# el de la imagen cuando la ventana estira (960×540 contra 1920×1080).
	var escala := float(img.get_width()) / maxf(cam.get_viewport().get_visible_rect().size.x, 1.0)
	var c := cam.unproject_position(centro) * escala
	var borde := cam.unproject_position(centro + Vector3(RADIO_NAVE_MUNDO * 0.5, 0.0, 0.0)) * escala
	var medio := maxi(int(c.distance_to(borde)), 4)
	var suma := 0.0
	var n := 0
	for y in range(int(c.y) - medio, int(c.y) + medio, 2):
		for x in range(int(c.x) - medio, int(c.x) + medio, 2):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			suma += img.get_pixel(x, y).get_luminance()
			n += 1
	return suma / maxf(n, 1.0)

## Espera a que el latido que se va a dibujar esté en lo alto.
func _esperar_cresta() -> void:
	var antes := _param("latido")
	for _i in 300:
		await _cuadros(1)
		var l := _param("latido")
		var sube := l > antes
		antes = l
		if l > 0.97 and sube:
			return

## La imagen que se acaba de dibujar, sin lo que pinta la pantalla encima (la
## portada), y la cámara de jugar. Si no se puede, [null, null].
func _foto() -> Array:
	var pantalla: CanvasItem = inst.get("_vista") as CanvasItem
	var se_veia := pantalla != null and pantalla.visible
	if pantalla != null:
		pantalla.visible = false
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if pantalla != null:
		pantalla.visible = se_veia
	var cam: Camera3D = mn.get("_candelero").get("_cam") if mn.get("_candelero") != null else null
	if img == null or cam == null:
		return [null, null]
	return [img, cam]

## Un punto del mundo en los píxeles de la imagen (la ventana puede estirar).
func _en_imagen(img: Image, cam: Camera3D, p: Vector3) -> Vector2:
	var escala := float(img.get_width()) / maxf(cam.get_viewport().get_visible_rect().size.x, 1.0)
	return cam.unproject_position(p) * escala

## Dentro del disco (el cuadrado de medio radio a cada lado del centro): la
## claridad media, la fracción a 245 o más y la desviación (0..1).
func _cuadro_del_disco(centro: Vector3) -> Dictionary:
	var f: Array = await _foto()
	var img: Image = f[0]
	var cam: Camera3D = f[1]
	if img == null:
		return {"media": -1.0, "quemado": 1.0, "desv": 0.0}
	var c := _en_imagen(img, cam, centro)
	var medio := maxi(int(c.distance_to(_en_imagen(img, cam, centro + Vector3(RADIO_NAVE_MUNDO * 0.5, 0.0, 0.0)))), 4)
	var vals: Array[float] = []
	for y in range(int(c.y) - medio, int(c.y) + medio, 2):
		for x in range(int(c.x) - medio, int(c.x) + medio, 2):
			if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
				vals.append(img.get_pixel(x, y).get_luminance())
	var suma := 0.0
	var quemados := 0
	for v in vals:
		suma += v
		if v >= 245.0 / 255.0:
			quemados += 1
	var n := maxf(float(vals.size()), 1.0)
	var media := suma / n
	var var2 := 0.0
	for v in vals:
		var2 += (v - media) * (v - media)
	return {"media": media, "quemado": float(quemados) / n, "desv": sqrt(var2 / n)}

## La claridad media del aro de 1,3 a 2 radios de bola alrededor de la bola, en
## pantalla (sin la bola). -1 si no se puede.
func _aro_de_la_bola(p: Vector3) -> float:
	var f: Array = await _foto()
	var img: Image = f[0]
	var cam: Camera3D = f[1]
	if img == null:
		return -1.0
	var c := _en_imagen(img, cam, p)
	var rb := c.distance_to(_en_imagen(img, cam, p + cam.global_transform.basis.x.normalized() * float(mn.r_bola)))
	var suma := 0.0
	var n := 0
	for y in range(int(c.y - 2.0 * rb), int(c.y + 2.0 * rb) + 1):
		for x in range(int(c.x - 2.0 * rb), int(c.x + 2.0 * rb) + 1):
			var d := Vector2(x, y).distance_to(c)
			if d < 1.3 * rb or d > 2.0 * rb or x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			suma += img.get_pixel(x, y).get_luminance()
			n += 1
	return suma / maxf(n, 1.0) if n > 0 else -1.0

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
