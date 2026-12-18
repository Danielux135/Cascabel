extends RefCounted

## UNA NOCHE · MÓDULO «mejoras» · LO QUE SE VE DE LAS MEJORAS.
##
## Solo dibuja: LEE el estado de las mejoras (`noche.mejoras`, un
## `mejoras_noche.gd`) y no lo cambia nunca. Con `[mejoras] encendidas = false`
## (lo de serie) `noche.mejoras` es null: `actualizar` sale en su primera línea y
## no se crea NI UN nodo. Los nodos se crean la primera vez que hay mejoras.
##
## Todo son LUCES LISAS: planos sin sombrear que SUMAN luz (aditivos), sin sombra,
## fuera del reflejo del suelo (`CAPA_SIN_REFLEJO`) y sin colisión (la mesa es
## lógica aparte: no ve ningún nodo). Sin letras. Un color por mejora, ninguno
## dorado, para que no se confunda con las bocas que arden en ascua cuando la
## campana está armada (y con forma de ARO, no de flecha):
##   braseros  carmesí · lápidas  verde jade · vela  lila
##
##   1. LOS SITIOS ENCENDIDOS mientras hay oferta: un aro de luz en el suelo
##      alrededor de la flecha de la boca del CORO y de la de la CATACUMBA, y un
##      charco de luz al pie de cada una de las tres LÁPIDAS, del color de la
##      mejora que ofrece cada sitio, latiendo despacio (`LATE_HZ`).
##   2. LA MEJORA QUE LLEVAS: una ficha redonda de luz por cada una, colgada junto
##      a la vela, a la derecha del cirio, en fila (la más antigua a la izquierda).
##      Va colgada del candelero (hija de su hierro): se mueve y se esconde con él.
##   3. LOS BRASEROS DE LA NAVE AL ROJO BLANCO (con la de los braseros): con cada
##      brasero seguido, su ascua brilla más y un charco de luz bajo cada uno pasa
##      del rojo al blanco; a `RACHA_LLENA` seguidos, del todo. La pala (o la bola
##      perdida) pone la cuenta a cero y se apagan.
##   4. EL HUECO DE CADA LÁPIDA TUMBADA (con la de las lápidas): luz fija verde en
##      el sitio de cada lápida caída, mientras está caída.
##   5. EL GOTERÓN (con la de la vela): cuando una fila da sus segundos, una gota
##      de luz lila sube por el cirio, del plato a la punta, en `GOTERON_S`.
##
## LO QUE SE LE PREGUNTA (para las sondas): `creados()`, `contar()`,
## `sitios_vistos()`, `fichas_vistas()`, `huecos_vistos()`, `braseros_vistos()`,
## `racha_vista()`, `goteron()`.

const Nucleo := preload("res://cripta3d/mundo_cripta.gd")

## ---- LOS NÚMEROS DE FORMA (se preguntarán) ----
## Los colores de cada mejora (lineales; más de 1 = más fuerte).
const COLOR := {
	"braseros": Color(1.0, 0.10, 0.22),
	"lapidas": Color(0.20, 1.0, 0.52),
	"vela": Color(0.62, 0.42, 1.0),
}
## El latido de los sitios encendidos: veces por segundo (el disco armado late a
## 1,2: este va más despacio para no confundirse) y de cuánto a cuánto.
const LATE_HZ := 0.5
const LATE_MIN := 0.55
const FUERZA_SITIO := 1.6
## El aro de las bocas: dónde va (la flecha de bombillas de cada boca está a estos
## px de ella, `cripta3d/mundo/railes.gd` DIST_FLECHA) y su radio (px de mesa).
const FLECHA := {"estacion": 36.0, "gusano": 44.0}
const RADIO_ARO := 30.0
## El charco al pie de cada lápida (px de mesa) y el del hueco de la tumbada.
const RADIO_LAPIDA := 19.0
const RADIO_HUECO := 13.0
const FUERZA_HUECO := 2.2
## Sobre el suelo (unidades): por encima de la placa de la flecha (0,014) y del
## disco (0,015).
const ALTO_SUELO := 0.018
## Los braseros: cuántos seguidos son «del todo» (con los números de serie, el
## décimo seguido ya vale el tope, 1.000), el radio del charco (px de mesa), lo que
## sube el ascua a tope y los colores de rojo a blanco.
const RACHA_LLENA := 10
const RADIO_BRASERO := 34.0
const ASCUA_MAS := 14.0
const ROJO := Color(1.0, 0.22, 0.06)
const BLANCO := Color(1.0, 0.86, 0.62)
const FUERZA_BRASERO := 3.4
## Las fichas junto a la vela, en el marco del candelero (unidades del candelero:
## el cirio tiene 0,046 de radio y el plato está a 0,20 de alto): la primera, su
## paso a la derecha, su alto y su tamaño.
const FICHA_X0 := 0.104
const FICHA_PASO := 0.054
const FICHA_Y := 0.34
const FICHA_TAM := 0.052
const FUERZA_FICHA := 1.8
## El goterón: lo que tarda en subir, lo que tarda en apagarse arriba, su tamaño
## (ancho, alto) en unidades del candelero, y a qué distancia del eje del cirio va.
const GOTERON_S := 1.2
const GOTERON_FIN_S := 0.4
const GOTERON_TAM := Vector2(0.036, 0.054)
const GOTERON_Z := 0.05
const FUERZA_GOTERON := 1.0
## El marco del candelero (copiado de `candelero.gd`: el plato).
const Y_PLATO := 0.20

## La luz lisa: un disco o un aro con el borde suave, que SUMA su color. `nucleo`:
## hasta dónde (fracción del radio) luce entera; por debajo de 0,3, el borde se
## difumina más (un charco). La del goterón no suma: se PONE encima (`MEZCLA`),
## porque sobre la cera clara una luz que suma sale blanca y no se ve su color.
const SOMBREADOR := """
shader_type spatial;
render_mode unshaded, MEZCLA, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 color = vec3(1.0);
uniform float fuerza = 1.0;
uniform float aro = 0.0;
uniform float nucleo = 0.15;
void fragment() {
	float d = length(UV - vec2(0.5)) * 2.0;
	float a;
	if (aro > 0.0) {
		float ancho = (1.0 - aro) * 0.5;
		a = 1.0 - smoothstep(0.0, ancho, abs(d - (1.0 - ancho)));
	} else {
		a = 1.0 - smoothstep(nucleo, 1.0, d);
		if (nucleo < 0.3) {
			a *= a;
		}
	}
	ALBEDO = color * fuerza;
	ALPHA = clamp(a, 0.0, 1.0);
}
"""

var _mundo: Nucleo
var _sh: Shader = null
var _sh_mezcla: Shader = null
## Todo lo creado (para contar y esconder).
var _mios: Array[GeometryInstance3D] = []
## sitio → [nodos]: "coro" y "catacumba" un aro; "lapidas" un charco por lápida.
var _sitios: Dictionary = {}
var _huecos: Array[MeshInstance3D] = []
## Las lápidas (colisionadores del banco 0), en el orden de `_huecos`.
var _lapidas: Array = []
var _brasas: Array[MeshInstance3D] = []
## Los braseros de la NAVE (diccionarios de `piezas.gd`), en el orden de `_brasas`.
var _braseros: Array = []
var _fichas: Array[MeshInstance3D] = []
var _goteron: MeshInstance3D = null
var _escondido := true
var _t := 0.0
var _velas_vistas := -1
## s desde que empezó a subir el goterón; < 0, no hay.
var _got_t := -1.0
var _racha_vista := 0

func montar(mundo: Node3D) -> void:
	_mundo = mundo as Nucleo

func actualizar(delta: float) -> void:
	var m: Object = _estado()
	if m == null:
		if not _escondido:
			_esconder()
		return
	if _mios.is_empty():
		_crear()
	_escondido = false
	_t += delta
	_poner_sitios(m)
	_poner_huecos(m)
	_poner_braseros(m)
	_poner_fichas(m)
	_poner_goteron(m, delta)

## El estado de las mejoras, o null (apagadas, sin noche o sin mundo).
func _estado() -> Object:
	if _mundo == null or _mundo.get("noche") == null:
		return null
	return _mundo.noche.get("mejoras")

func _esconder() -> void:
	_escondido = true
	_got_t = -1.0
	_velas_vistas = -1
	for gi in _mios:
		if is_instance_valid(gi):
			gi.visible = false

# ------------------------------------------------------------------ montar

func _material(color: Color, aro: float, nucleo: float = 0.15, suma: bool = true) -> ShaderMaterial:
	if _sh == null:
		_sh = Shader.new()
		_sh.code = SOMBREADOR.replace("MEZCLA", "blend_add")
		_sh_mezcla = Shader.new()
		_sh_mezcla.code = SOMBREADOR.replace("MEZCLA", "blend_mix")
	var m := ShaderMaterial.new()
	m.shader = _sh if suma else _sh_mezcla
	m.set_shader_parameter("color", Vector3(color.r, color.g, color.b))
	m.set_shader_parameter("fuerza", 1.0)
	m.set_shader_parameter("aro", aro)
	m.set_shader_parameter("nucleo", nucleo)
	return m

## Una luz lisa: tumbada en el suelo (`suelo`) o de cara (en el marco del candelero).
func _luz(nombre: String, tam: Vector2, suelo: bool, aro: float, padre: Node) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nombre
	if suelo:
		var p := PlaneMesh.new()
		p.size = tam
		mi.mesh = p
	else:
		var q := QuadMesh.new()
		q.size = tam
		mi.mesh = q
	mi.material_override = _material(Color.WHITE, aro)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = Nucleo.CAPA_SIN_REFLEJO
	mi.visible = false
	padre.add_child(mi)
	_mios.append(mi)
	return mi

func _en_suelo(mi: MeshInstance3D, p: Vector2) -> void:
	mi.position = Vector3(p.x * Nucleo.E, _mundo.altura_en(p) + ALTO_SUELO, p.y * Nucleo.E)

func _crear() -> void:
	var mesa: Object = _mundo.get("mesa")
	# Los aros de las bocas: alrededor de la placa de la flecha de cada una.
	for sitio: String in ["coro", "catacumba"]:
		var nombre: String = {"coro": "estacion", "catacumba": "gusano"}[sitio]
		var aro := _luz("MejoraSitio_" + sitio, Vector2.ONE * RADIO_ARO * 2.0 * Nucleo.E, true, 0.72, _mundo)
		var r: Object = null
		if mesa != null:
			for rr in mesa.rampas:
				if rr.nombre == nombre:
					r = rr
		if r != null:
			var boca: Vector2 = r.puntos[0]
			var hacia: Vector2 = r.tangente_en(0.0).normalized()
			_en_suelo(aro, boca - hacia * float(FLECHA[nombre]))
		_sitios[sitio] = [aro]
	# Las lápidas: un charco al pie de cada una y, aparte, el de su hueco.
	var charcos: Array = []
	if mesa != null and mesa.bancos.size() > 0:
		_lapidas = mesa.bancos[0].duplicate()
	for k in _lapidas.size():
		var c: Vector2 = _lapidas[k].centro()
		var ch := _luz("MejoraSitio_lapida%d" % k, Vector2.ONE * RADIO_LAPIDA * 2.0 * Nucleo.E, true, 0.0, _mundo)
		_en_suelo(ch, c)
		charcos.append(ch)
		var h := _luz("MejoraHueco%d" % k, Vector2.ONE * RADIO_HUECO * 2.0 * Nucleo.E, true, 0.0, _mundo)
		_en_suelo(h, c)
		h.position.y += 0.002
		_huecos.append(h)
	_sitios["lapidas"] = charcos
	# Los braseros de la NAVE (los de arriba son incensarios).
	var piezas: Object = _mundo.modulo("piezas") if _mundo.has_method("modulo") else null
	if piezas != null and piezas.get("_braseros") != null:
		for s: Dictionary in piezas.get("_braseros"):
			var c: Vector2 = s["centro"]
			if c.y > 570.0:
				_braseros.append(s)
				var b := _luz("MejoraBrasero%d" % _brasas.size(), Vector2.ONE * RADIO_BRASERO * 2.0 * Nucleo.E,
					true, 0.0, _mundo)
				_en_suelo(b, c)
				_brasas.append(b)
	# Las fichas y el goterón: se cuelgan del candelero en cuanto lo hay.
	for k in 3:
		_fichas.append(_luz("MejoraFicha%d" % k, Vector2.ONE * FICHA_TAM, false, 0.0, _mundo))
		_fichas[k].material_override = _material(Color.WHITE, 0.0, 0.55)
	_goteron = _luz("MejoraGoteron", GOTERON_TAM, false, 0.0, _mundo)
	_goteron.material_override = _material(Color.WHITE, 0.0, 0.45, false)

## El nodo del candelero del que se cuelga lo de junto a la vela (su hierro, que
## el candelero coloca cada cuadro junto a la cámara). null si no hay candelero.
func _percha() -> Node3D:
	var cand: Object = _mundo.get("_candelero")
	if cand == null:
		return null
	var suyos: Array = cand.get("_mios")
	if suyos == null or suyos.is_empty() or not is_instance_valid(suyos[0]):
		return null
	return suyos[0] as Node3D

func _colgar(mi: MeshInstance3D, percha: Node3D) -> bool:
	if percha == null:
		return false
	if mi.get_parent() != percha:
		if mi.get_parent() != null:
			mi.get_parent().remove_child(mi)
		percha.add_child(mi)
	return true

static func _pintar(mi: MeshInstance3D, color: Color, fuerza: float) -> void:
	var m := mi.material_override as ShaderMaterial
	m.set_shader_parameter("color", Vector3(color.r, color.g, color.b))
	m.set_shader_parameter("fuerza", fuerza)

# ------------------------------------------------------------------ cada cuadro

func _poner_sitios(m: Object) -> void:
	var encendidos: Dictionary = m.get("encendidos")
	var late := lerpf(LATE_MIN, 1.0, 0.5 + 0.5 * sin(_t * TAU * LATE_HZ))
	for sitio: String in _sitios:
		var si := encendidos.has(sitio)
		var color: Color = COLOR.get(str(encendidos.get(sitio, "")), Color.WHITE)
		for mi: MeshInstance3D in _sitios[sitio]:
			mi.visible = si
			if si:
				_pintar(mi, color, FUERZA_SITIO * late)

func _poner_huecos(m: Object) -> void:
	var si := bool(m.call("tiene", "lapidas"))
	for k in _huecos.size():
		var caida: bool = si and not bool(_lapidas[k].activo)
		_huecos[k].visible = caida
		if caida:
			_pintar(_huecos[k], COLOR["lapidas"], FUERZA_HUECO)

func _poner_braseros(m: Object) -> void:
	var racha := int(m.get("racha_braseros")) if bool(m.call("tiene", "braseros")) else 0
	_racha_vista = racha
	var f := clampf(float(racha) / float(RACHA_LLENA), 0.0, 1.0)
	for k in _brasas.size():
		_brasas[k].visible = racha > 0
		if racha <= 0:
			continue
		_pintar(_brasas[k], ROJO.lerp(BLANCO, f), FUERZA_BRASERO * lerpf(0.35, 1.0, f))
		# El ascua: `piezas.gd` la pone cada cuadro antes que esto; aquí se le suma.
		var s: Dictionary = _braseros[k]
		var ascua := s.get("ascua") as ShaderMaterial
		if ascua != null:
			var e := float(ascua.get_shader_parameter("energia"))
			ascua.set_shader_parameter("energia", e + ASCUA_MAS * f)

func _poner_fichas(m: Object) -> void:
	var cogidas: Array = m.get("cogidas")
	var percha := _percha()
	var compensa := float(_mundo.call("luz_compensada")) if _mundo.has_method("luz_compensada") else 1.0
	for k in _fichas.size():
		var mi := _fichas[k]
		var si := k < cogidas.size() and _colgar(mi, percha)
		mi.visible = si
		if si:
			mi.transform = Transform3D(Basis.IDENTITY, Vector3(FICHA_X0 + FICHA_PASO * k, FICHA_Y, 0.0))
			_pintar(mi, COLOR.get(str(cogidas[k]), Color.WHITE), FUERZA_FICHA * compensa)

func _poner_goteron(m: Object, delta: float) -> void:
	var dadas := int(m.get("velas_dadas"))
	if _velas_vistas < 0 or dadas < _velas_vistas:
		_velas_vistas = dadas
	elif dadas > _velas_vistas:
		_velas_vistas = dadas
		_got_t = 0.0
	var percha := _percha()
	if _got_t < 0.0 or not _colgar(_goteron, percha):
		_goteron.visible = false
		return
	_got_t += delta
	if _got_t > GOTERON_S + GOTERON_FIN_S:
		_got_t = -1.0
		_goteron.visible = false
		return
	var cand: Object = _mundo.get("_candelero")
	var arriba := Y_PLATO + float(cand.get("_alto_visto"))
	var s := clampf(_got_t / GOTERON_S, 0.0, 1.0)
	var y := lerpf(Y_PLATO + 0.03, arriba - 0.01, smoothstep(0.0, 1.0, s))
	var apaga := 1.0 - clampf((_got_t - GOTERON_S) / GOTERON_FIN_S, 0.0, 1.0)
	var compensa := float(_mundo.call("luz_compensada")) if _mundo.has_method("luz_compensada") else 1.0
	_goteron.visible = true
	_goteron.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, y, GOTERON_Z))
	# Se pone encima de la cera (no suma): su color tal cual, y se va apagando arriba.
	_pintar(_goteron, COLOR["vela"], FUERZA_GOTERON * compensa)
	_goteron.transparency = 1.0 - apaga

# ------------------------------------------------------------------ preguntas

## Cuántos nodos hay creados (0 de serie).
func creados() -> int:
	return _mios.size()

func contar() -> Dictionary:
	var n := 0
	for gi in _mios:
		if is_instance_valid(gi) and gi.is_visible_in_tree():
			n += 1
	return {"mallas": n, "llamadas": n}

## Los nodos de luz de cada sitio que se ven: sitio → cuántos.
func sitios_vistos() -> Dictionary:
	var d := {}
	for sitio: String in _sitios:
		var n := 0
		for mi: MeshInstance3D in _sitios[sitio]:
			if mi.is_visible_in_tree():
				n += 1
		if n > 0:
			d[sitio] = n
	return d

## Los nodos de luz de los sitios (sitio → [MeshInstance3D]).
func nodos_sitio() -> Dictionary:
	return _sitios

## Las fichas que se ven, en orden.
func fichas_vistas() -> Array[MeshInstance3D]:
	var a: Array[MeshInstance3D] = []
	for mi in _fichas:
		if mi.is_visible_in_tree():
			a.append(mi)
	return a

func huecos_vistos() -> int:
	var n := 0
	for mi in _huecos:
		if mi.is_visible_in_tree():
			n += 1
	return n

func braseros_vistos() -> Array[MeshInstance3D]:
	var a: Array[MeshInstance3D] = []
	for mi in _brasas:
		if mi.is_visible_in_tree():
			a.append(mi)
	return a

## La racha que se está enseñando (0 sin la mejora de los braseros).
func racha_vista() -> int:
	return _racha_vista

## El goterón: el nodo si se ve, o null.
func goteron() -> MeshInstance3D:
	return _goteron if _goteron != null and _goteron.is_visible_in_tree() else null
