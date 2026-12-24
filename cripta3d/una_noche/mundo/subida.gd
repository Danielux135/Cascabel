extends RefCounted

## UNA NOCHE · MÓDULO «subida» · EL ÁBSIDE ENCENDIDO Y EL ARO DE LA ESCALINATA (23-dic).
##
## Con `[sala] subir_vale` de más de 1, completar la ESCALINATA enciende el ÁBSIDE y lo de
## arriba vale más. Aquí solo se dibuja; qué toca lo dice la escena (`una_noche.gd::_que_aro`)
## en `mundo_noche.gd::abside_ver`:
##
##   0  nada. Mientras no sea otra cosa no se crea NI UN nodo: con `subir_vale = 1.0`, nunca.
##   1  un ARO que late despacio en el suelo, en la boca de la ESCALINATA: se puede subir.
##   2  el ÁBSIDE encendido: un charco de luz ámbar bajo cada INCENSARIO, cada EXVOTO, el TORNO y
##      el RELICARIO, y un aro en la boca del ALTAR. Fijos.
##
## NO SE PUEDE LLAMAR «abside»: la mesa grande ya tiene un módulo con ese nombre (sus luces y su
## suelo de arriba) y uno de la demo que se llame igual lo sustituye, también con todo apagado.
##
## Son las mismas luces lisas que las de las mejoras (`mejoras.gd`): planos que suman luz, sin
## sombra, fuera del reflejo y sin colisión. En la pausa, quietos.

const Nucleo := preload("res://cripta3d/mundo_cripta.gd")
## De aquí sale el sombreador (y nada más): el mismo aro y el mismo charco.
const Mejoras := preload("res://cripta3d/una_noche/mundo/mejoras.gd")

## ---- LOS NÚMEROS DE FORMA (de tacto: se juzgan en foto) ----
const AMBAR := Color(1.0, 0.62, 0.16)
## Con más fuerza el ámbar sale crema, del color de la campana del suelo (visto: el aro a 1,6).
const FUERZA_ARO := 1.15
const FUERZA_CHARCO := 0.9
## El de los INCENSARIOS, aparte: su cuerpo tapa el centro del charco y solo asoma el borde.
const FUERZA_INCENSARIO := 1.1
## El latido del aro de la ESCALINATA: veces por segundo y de cuánto a cuánto.
const LATE_HZ := 0.5
const LATE_MIN := 0.55
## Lo hueco del aro (fracción del radio) y los radios (px de mesa).
const ARO := 0.72
const RADIO_ARO := 30.0
const RADIO_INCENSARIO := 52.0
const RADIO_EXVOTO := 19.0
const RADIO_TORNO := 26.0
const RADIO_RELICARIO := 30.0
## Sobre el suelo (unidades), como las de las mejoras.
const ALTO_SUELO := 0.018
## Cuáles son las de arriba en las listas de la mesa.
const INCENSARIOS := [3, 4, 5]
const BANCO_EXVOTOS := 2
const TORNO := 2
const RELICARIO := 1

var _mundo: Nucleo
var _sh: Shader = null
## El aro de la boca de la ESCALINATA y las luces de arriba.
var _aro: MeshInstance3D = null
var _luces: Array[MeshInstance3D] = []
var _t := 0.0

func montar(mundo: Node3D) -> void:
	_mundo = mundo as Nucleo

func actualizar(delta: float) -> void:
	var ver := int(_mundo.get("abside_ver"))
	if _aro == null:
		if ver == 0:
			return
		_crear()
	if _mundo.has_method("en_pausa") and bool(_mundo.call("en_pausa")):
		delta = 0.0
	_t += delta
	var compensa := float(_mundo.call("luz_compensada")) if _mundo.has_method("luz_compensada") else 1.0
	_aro.visible = ver == 1
	if _aro.visible:
		_fuerza(_aro, FUERZA_ARO * compensa * lerpf(LATE_MIN, 1.0, 0.5 + 0.5 * sin(_t * TAU * LATE_HZ)))
	for mi in _luces:
		mi.visible = ver == 2
		if mi.visible:
			_fuerza(mi, compensa * float(mi.get_meta("fuerza")))

## Empieza otra noche (o se vuelve a la portada): nada a la vista y el latido desde el principio.
func reiniciar() -> void:
	_t = 0.0
	if _aro != null:
		_aro.visible = false
	for mi in _luces:
		mi.visible = false

# ------------------------------------------------------------------ montar

func _crear() -> void:
	var mesa: Nucleo.MesaCripta = _mundo.mesa
	_aro = _luz("AbsideAro", _boca("escalinata"), RADIO_ARO, ARO, FUERZA_ARO)
	for k in INCENSARIOS.size():
		_luces.append(_luz("AbsideLuzIncensario%d" % k, mesa.bumpers[INCENSARIOS[k]], RADIO_INCENSARIO, 0.0, FUERZA_INCENSARIO))
	for k in mesa.bancos[BANCO_EXVOTOS].size():
		_luces.append(_luz("AbsideLuzExvotos%d" % k, mesa.bancos[BANCO_EXVOTOS][k].centro(), RADIO_EXVOTO, 0.0, FUERZA_CHARCO))
	_luces.append(_luz("AbsideLuzTorno", mesa.giradores[TORNO], RADIO_TORNO, 0.0, FUERZA_CHARCO))
	_luces.append(_luz("AbsideLuzRelicario", mesa.platillos[RELICARIO].centro, RADIO_RELICARIO, 0.0, FUERZA_CHARCO))
	_luces.append(_luz("AbsideLuzAltar", _boca("altar"), RADIO_ARO, ARO, FUERZA_ARO))

## La boca de un raíl, buscado por su nombre.
func _boca(rail: String) -> Vector2:
	for r in _mundo.mesa.rampas:
		if r.nombre == rail:
			return r.puntos[0]
	push_error("subida.gd: no hay raíl «%s»" % rail)
	return Vector2.ZERO

func _luz(nombre: String, p: Vector2, radio: float, aro: float, fuerza: float) -> MeshInstance3D:
	if _sh == null:
		_sh = Shader.new()
		_sh.code = Mejoras.SOMBREADOR.replace("MEZCLA", "blend_add")
	var plano := PlaneMesh.new()
	plano.size = Vector2.ONE * radio * 2.0 * Nucleo.E
	var m := ShaderMaterial.new()
	m.shader = _sh
	m.set_shader_parameter("color", Vector3(AMBAR.r, AMBAR.g, AMBAR.b))
	m.set_shader_parameter("fuerza", fuerza)
	m.set_shader_parameter("aro", aro)
	m.set_shader_parameter("nucleo", 0.15)
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = plano
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = Nucleo.CAPA_SIN_REFLEJO
	mi.visible = false
	mi.set_meta("fuerza", fuerza)
	mi.position = Vector3(p.x * Nucleo.E, _mundo.altura_en(p) + ALTO_SUELO, p.y * Nucleo.E)
	_mundo.add_child(mi)
	return mi

static func _fuerza(mi: MeshInstance3D, f: float) -> void:
	(mi.material_override as ShaderMaterial).set_shader_parameter("fuerza", f)

# ------------------------------------------------------------------ preguntas

## Los nodos que se ven, por su nombre (para las sondas).
func vistos() -> PackedStringArray:
	var s := PackedStringArray()
	if _aro != null and _aro.is_visible_in_tree():
		s.append(String(_aro.name))
	for mi in _luces:
		if mi.is_visible_in_tree():
			s.append(String(mi.name))
	return s
