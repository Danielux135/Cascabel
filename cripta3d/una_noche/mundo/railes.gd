extends "res://cripta3d/mundo/railes.gd"

## UNA NOCHE · LOS RAÍLES. Es el módulo de siempre (`cripta3d/mundo/railes.gd`,
## que comparten las otras mesas y aquí NO se toca) con dos cosas más, solo en la
## demo:
##
##   1. LAS BOCAS QUE ARDEN. Con la campana ARMADA arden solo las flechas de los
##      raíles que la tocan esa noche (`[tocan]` de `numeros.cfg`, leído de las
##      reglas: `mundo.noche.tocan`). Arder es: la ola de bombillas corre más
##      deprisa, las bombillas y su charco se ponen más claros y color de ascua, y
##      toda la flecha late a 1,2 veces por segundo, como el disco de la campana.
##      Las flechas de los raíles que no la tocan se quedan como en reposo, y la
##      luz de reposo de las bombillas de cada raíl solo sube en los que la tocan.
##      Sin armar, todas son la flecha de siempre, a medio gas.
##      Interruptor: `[sala] bocas_arden` (de serie, true). Con false, o sin noche
##      (`ver_sala.tscn`), las flechas hacen lo de siempre: armada, corren todas
##      más deprisa y por igual.
##
##   2. LA FLECHA DEL ALTAR. El ALTAR no tenía flecha y ahora toca la campana: se
##      le pone una de la misma familia (placa de hierro con bombillas ámbar), en su
##      boca del ábside. Está siempre, también con `bocas_arden = false` (entonces
##      hace lo mismo que las otras cuatro). La ESCALINATA no toca y no lleva.
##
## CÓMO SE HACE SIN TOCAR EL DE SIEMPRE
##   · Las bombillas de todas las flechas compartían un solo material, con el
##     color para todas. Para que una arda en ascua y la de al lado no, cada flecha
##     lleva aquí su PROPIO material (una copia del de siempre: el mismo
##     sombreador, así que no hay nada nuevo que compilar), y su propio charco.
##     Se hace desviando, mientras se monta cada flecha, las piezas «luz» y
##     «charco» a esos materiales (`_st_p`, `_material_de`).
##   · La flecha del altar es la del módulo de siempre copiada tal cual
##     (`_montar_flecha_nueva`), con una sola diferencia: la distancia a su boca
##     sale de `DIST_NUEVAS` (la tabla de siempre es una constante que no tiene
##     el altar). Las otras cuatro se montan con el código de siempre.
##   · Cada cuadro, primero calcula todo el de siempre (`super.actualizar`) y
##     luego, si arden, cambia las casillas de las flechas y pasa las listas a
##     cada material.
##
## LOS NÚMEROS de cómo arde van juntos aquí abajo. Son de TACTO, elegidos mirando
## capturas, y una foto no enseña ni el latido ni la ola: se preguntan jugando.

const Noche := preload("res://cripta3d/prueba/noche.gd")

## Las flechas que pone la demo y no el de siempre: a cuántos píxeles de su boca
## va la placa (hacia atrás, por donde llega la bola) y cuánto se aparta a un lado
## (a la derecha de quien entra; 0 = en la misma línea, como las otras cuatro).
## LA DEL ALTAR, EN LÍNEA CON SU BOCA y más cerca que las otras (18 px, no 36):
## detrás de ella está el DISCO de la campana del ábside (`mundo/disco.gd`), luz
## que se suma por encima. Con el disco de antes (centro (200, 440), radio 46)
## iba apartada 34 px a un lado, a 22, y apuntaba en paralelo al raíl, hacia el
## estrado. Con el de ahora (centro (188, 456), radio 38), a 18 px en línea solo
## un 6 % de la placa cae dentro del disco (16 % con las lenguas); a 36, como el
## CORO, caería casi la mitad. Se pregunta.
const DIST_NUEVAS := {"altar": 18.0}
const LADO_NUEVAS := {"altar": 0.0}

## EL LATIDO: veces por segundo. El mismo que el disco de la campana.
const LATIDO_HZ := 1.2
## Lo que tarda en encenderse o apagarse el arder (s): no a saltos.
const ARDER_S := 0.35

## CÓMO ARDE una flecha (lo de siempre, entre paréntesis, es lo que hacen en
## reposo; armadas, las de siempre corrían a 1,6 y con la ola a 1,10):
## - la luz de reposo de sus bombillas, de `ARDE_REPOSO` a `ARDE_REPOSO` +
##   `ARDE_LATE` con el latido (0,10);
## Con la primera tanda (0,22 + 0,30, charco 0,70 + 0,35, energía 5,5 y el
## centro de la bombilla sin tocar) armada no se distinguía en captura cuál ardía
## y cuál no: el centro, casi blanco, se comía el color.
const ARDE_REPOSO := 0.45
const ARDE_LATE := 0.40
## - la ola que corre hacia la boca: su fuerza (0,75) y cuántas olas por segundo
##   (0,7). Dos olas por latido: corre al paso del disco;
const ARDE_CORRE := 1.2
const ARDE_OLAS := LATIDO_HZ * 2.0
## - el charco de la losa, de `ARDE_CHARCO` a `ARDE_CHARCO` + `ARDE_CHARCO_LATE`
##   (0,30), y su fuerza (0,55);
const ARDE_CHARCO := 1.2
const ARDE_CHARCO_LATE := 0.6
const ARDE_CHARCO_FUERZA := 0.9
## - lo que brilla el filamento (4,0);
const ARDE_ENERGIA := 7.0
## - y el color: el cuerpo de la bombilla pasa del ámbar al de la ascua, y el
##   centro, de casi blanco (`ORO_CLARO`) a naranja claro; el charco, igual.
var ascua_bombilla := Paleta.NARANJA.lerp(Paleta.ROJO_LUZ, 0.6)
var ascua_centro := Paleta.ORO_CLARO.lerp(Paleta.NARANJA, 0.55)
var ascua_charco := Paleta.NARANJA.lerp(Paleta.ROJO_LUZ, 0.4)
## Lo que sube la luz de reposo de las bombillas de un raíl que la toca (las de
## siempre subían todas 0,07 con la campana armada).
const ARDE_RAIL := 0.07

## Los colores de siempre (los de `_preparar_materiales` del módulo de siempre).
var _ambar_siempre := Color.WHITE
var _charco_siempre := Color.WHITE
var _clara_siempre := Color.WHITE
var _fuerza_siempre := 0.55
## nombre del raíl → su material de bombillas y su material de charco.
var _luz_de: Dictionary = {}
var _charco_flecha: Dictionary = {}
## nombre del raíl → lo que arde ahora su flecha (0..1).
var _arde: Dictionary = {}
## Mientras se monta la flecha de este raíl, sus piezas «luz» y «charco» van a
## sus materiales propios ("" = a los de siempre).
var _en_flecha := ""

func montar(mundo: Node3D) -> void:
	super.montar(mundo)
	_ambar_siempre = _luces.get_shader_parameter("luz_ambar")
	_charco_siempre = _charco.get_shader_parameter("color")
	_clara_siempre = _luces.get_shader_parameter("luz_clara")
	# La fuerza del charco no la pone el de siempre: es la de su sombreador.
	var fuerza: Variant = _charco.get_shader_parameter("fuerza")
	_fuerza_siempre = float(fuerza) if fuerza != null else 0.55
	# Las flechas que el de siempre no pone (su tabla no las tiene).
	var hay_nuevas := false
	for nombre: String in DIST_NUEVAS:
		if not _guias.has(nombre) or bool(_guias[nombre]["flecha"]):
			continue
		var guia: Dictionary = _guias[nombre]
		_guia = float(GUIA_FLECHA + int(guia["indice"]))
		guia["flecha"] = true
		_montar_flecha(guia["rampa"])
		hay_nuevas = true
	if hay_nuevas:
		_cerrar_obra()

## Cada flecha con sus materiales propios. Las de la tabla de siempre, con el
## código de siempre; las nuevas, con su copia.
func _montar_flecha(r: Rampa) -> void:
	if not _luz_de.has(r.nombre):
		_luz_de[r.nombre] = _luces.duplicate()
		_charco_flecha[r.nombre] = _charco.duplicate()
		_arde[r.nombre] = 0.0
	_en_flecha = r.nombre
	if DIST_FLECHA.has(r.nombre):
		super._montar_flecha(r)
	else:
		_montar_flecha_nueva(r, float(DIST_NUEVAS.get(r.nombre, 36.0)),
			float(LADO_NUEVAS.get(r.nombre, 0.0)))
	_en_flecha = ""

func _st_p(p: Vector3, material: String) -> SurfaceTool:
	if _en_flecha != "" and (material == "luz" or material == "charco"):
		material = "%s@%s" % [material, _en_flecha]
	return super._st_p(p, material)

func _material_de(material: String) -> Material:
	var en := material.find("@")
	if en >= 0:
		var nombre := material.substr(en + 1)
		if material.begins_with("luz@"):
			return _luz_de[nombre]
		return _charco_flecha[nombre]
	return super._material_de(material)

## LA FLECHA DE UNA BOCA NUEVA: copia de `_montar_flecha` del módulo de siempre
## (placa de hierro, campo de cobre, flecha de bronce y bombillas ámbar en sus
## casquillos, todo a ras de suelo, y su charco), con la distancia `dist` y
## apartada `aparte` px a un lado (lo único que no hace la de siempre).
func _montar_flecha_nueva(r: Rampa, dist: float, aparte: float) -> void:
	var boca := r.puntos[0]
	var hacia := r.tangente_en(0.0).normalized()
	var lado := Vector2(-hacia.y, hacia.x)
	var c := boca - hacia * dist + lado * aparte
	var aqui := _mundo.a3(c, 0.0)
	var largo := 37.0
	var ancho := 25.0
	_placa(_st_p(aqui, "oxido"), _rect_romo(c, hacia, largo - 2.0, ancho - 2.0, 2.5),
		-0.002, 0.005, 0.8, 0.0012)
	var st := _st_p(aqui, "hierro")
	var a := largo * 0.5 - 1.6
	var b := ancho * 0.5 - 1.6
	for s: float in [-1.0, 1.0]:
		_placa(st, _rect_romo(c + lado * b * s, hacia, largo, 3.6, 1.2), -0.002, 0.014, 1.0, 0.0035)
		_placa(st, _rect_romo(c + hacia * a * s, hacia, 3.6, ancho - 5.0, 1.2), -0.002, 0.014,
			1.0, 0.0035)
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			_remache(st, _mundo.a3(c + hacia * a * sx + lado * b * sy, 0.014), Vector3.UP, 0.0036)
	var bronce := _st_p(aqui, "laton")
	_placa(bronce, PackedVector2Array([
		c + hacia * -15.5 + lado * 2.9, c + hacia * 0.5 + lado * 2.9,
		c + hacia * 0.5 - lado * 2.9, c + hacia * -15.5 - lado * 2.9]), 0.002, 0.010, 1.0, 0.002)
	_placa(bronce, PackedVector2Array([
		c + hacia * -1.0 + lado * 11.2, c + hacia * 15.5, c + hacia * -1.0 - lado * 11.2]),
		0.002, 0.010, 1.0, 0.002)
	var luz := _st_p(aqui, "luz")
	for q: Vector2 in FLECHA_BOMBILLAS:
		var pos := c + hacia * q.x + lado * q.y
		_tornear(bronce, _mundo.a3(pos, 0.0095), Vector3.UP, PackedVector2Array([
			Vector2(0.0, 0.0195), Vector2(0.0026, 0.0195), Vector2(0.004, 0.0162)]), 10, 0.8)
		_orden = (q.x + 13.0) / 25.0
		var perfil := PackedVector2Array()
		for i in 5:
			var ang := PI * 0.5 * float(i) / 4.0
			perfil.append(Vector2(sin(ang) * 0.0095, cos(ang) * 0.0152))
		_tornear(luz, _mundo.a3(pos, 0.0105), Vector3.UP, perfil, 8, 0.0)
		_orden = -1.0
	_charco_de(c, hacia, largo * 1.25, ancho * 1.5)

# ------------------------------------------------------------------ cada cuadro

func actualizar(delta: float) -> void:
	super.actualizar(delta)
	var noche: Object = _mundo.get("noche")
	var con_arder := noche != null and _interruptor("sala", "bocas_arden", true)
	if con_arder:
		_arder(delta, noche)
	else:
		for nombre: String in _arde:
			_arde[nombre] = 0.0
	_pasar_a_las_flechas()

## Lo que dice `numeros.cfg` en [apartado] clave, a través del mundo de la demo;
## sin él, el valor por defecto.
func _interruptor(apartado: String, clave: String, por_defecto: bool) -> bool:
	if not _mundo.has_method("interruptor"):
		return por_defecto
	return bool(_mundo.call("interruptor", apartado, clave, por_defecto))

## Los raíles que tocan la campana esa noche: la tabla de las reglas de la demo
## (`tocan`) o, con las reglas de siempre, los cuatro que pagan.
static func _tocan_de(noche: Object) -> Dictionary:
	var t: Variant = noche.get("tocan")
	if t is Dictionary:
		return t
	return Noche.RAILES_QUE_PAGAN

## 0..1, lento y regular, a `LATIDO_HZ`: la MISMA cuenta y el mismo reloj que el
## disco de la campana (`mundo/disco.gd`, «latido»), para que laten a la vez.
func latido() -> float:
	return 0.5 + 0.5 * sin(TAU * LATIDO_HZ * _mundo.tiempo)

## Sobre lo que ha dejado el de siempre en las listas: con la campana armada,
## las flechas de los raíles que la tocan arden y las demás, como en reposo; sin
## armar, todas como en reposo.
func _arder(delta: float, noche: Object) -> void:
	var armada := bool(noche.get("armada"))
	var tocan := _tocan_de(noche)
	var late := latido()
	for nombre: String in _guias:
		var guia: Dictionary = _guias[nombre]
		var indice: int = guia["indice"]
		var toca := armada and bool(tocan.get(nombre, false))
		_reposo[indice] = 0.13 + (ARDE_RAIL if toca else 0.0)
		if not bool(guia["flecha"]):
			continue
		var a := move_toward(float(_arde.get(nombre, 0.0)), 1.0 if toca else 0.0,
			delta / ARDER_S)
		_arde[nombre] = a
		var imp: float = guia["impulso"]
		var f := GUIA_FLECHA + indice
		_reposo[f] = lerpf(0.10, ARDE_REPOSO + ARDE_LATE * late, a)
		_corre[f] = lerpf(0.75, ARDE_CORRE, a)
		# La velocidad de la ola no se funde: a mitad de camino la ola saltaría.
		_velocidad[f] = (ARDE_OLAS if toca else 0.7) + 2.5 * imp
		_luz_charco[f] = lerpf(0.30, ARDE_CHARCO + ARDE_CHARCO_LATE * late, a) + imp * 1.6
	_luces.set_shader_parameter("reposo", _reposo)
	_charco.set_shader_parameter("luz", _luz_charco)

## Cada flecha tiene su material: se le pasan las listas de este cuadro y su
## color según lo que arde.
func _pasar_a_las_flechas() -> void:
	var reloj := _mundo.tiempo
	for nombre: String in _luz_de:
		var a := float(_arde.get(nombre, 0.0))
		var luz: ShaderMaterial = _luz_de[nombre]
		luz.set_shader_parameter("reloj", reloj)
		luz.set_shader_parameter("reposo", _reposo)
		luz.set_shader_parameter("corre", _corre)
		luz.set_shader_parameter("velocidad", _velocidad)
		luz.set_shader_parameter("cadena", _cadena)
		luz.set_shader_parameter("cabeza", _cabeza)
		luz.set_shader_parameter("fogonazo", _fogonazo)
		luz.set_shader_parameter("luz_ambar", _ambar_siempre.lerp(ascua_bombilla, a))
		luz.set_shader_parameter("luz_clara", _clara_siempre.lerp(ascua_centro, a))
		luz.set_shader_parameter("energia", lerpf(4.0, ARDE_ENERGIA, a))
		var charco: ShaderMaterial = _charco_flecha[nombre]
		charco.set_shader_parameter("luz", _luz_charco)
		charco.set_shader_parameter("color", _charco_siempre.lerp(ascua_charco, a))
		charco.set_shader_parameter("fuerza", lerpf(_fuerza_siempre, ARDE_CHARCO_FUERZA, a))
