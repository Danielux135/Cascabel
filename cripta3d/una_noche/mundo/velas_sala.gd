extends RefCounted

## UNA NOCHE · MÓDULO «velas_sala» · LAS VELAS QUE SE QUEDAN ENCENDIDAS.
##
## Cada cera ganada, en toda la vida de quien juega, enciende una vela para
## siempre en el suelo de la sala, al lado de la mesa. Es solo dibujo: nada choca
## con ellas, y ninguna lleva luz propia (ni una `Light3D`).
##
## CÓMO CRECEN
##   de 1 a `CHICAS` (40)   una vela pequeña por cada cera, en el suelo a la derecha
##                          de la mesa, entre ella y el brasero de pie: es el hueco
##                          vacío que se ve siempre con la bola en la planta de
##                          abajo. La primera va en el centro y las demás la rodean
##   de ahí en adelante     CIRIOS gordos, uno por cada `CERA_DE_CIRIO` (5) de cera, al
##                          fondo de la sala: primero a la derecha (desde la planta
##                          de arriba se ven de cerca) y luego a la izquierda. El que
##                          está a medias se enciende con la primera cera y crece
##                          con cada una: ninguna cera se queda sin verse
##   a partir de `cera_que_cabe()`   ya no cabe ninguna más: se queda como está
##
## EL SITIO DE LA VELA k ES SIEMPRE EL MISMO: sale de una rejilla con un desvío fijo
## por casilla (una cuenta con enteros, sin azar) y ordenada por lo lejos que cae de
## la primera. Encender otra no mueve ni reescribe las que había: solo se escribe
## la nueva (`escritas` las cuenta).
##
## LO QUE CUESTA: un solo nodo, una malla (la cera y su fuego: dos llamadas de
## dibujo) repetida con MultiMesh. Con 0 de cera no hay nada: ni nodo, ni malla,
## ni sombreador. Los dos sombreadores van aquí dentro.
##
## NO SE CONFUNDEN: el candelero va pegado a la pantalla, a la izquierda; las luces
## de las mejoras son de color y las flechas están en el suelo del campo. Estas son
## llamas pequeñas, cálidas y quietas (casi no se mueven, a propósito).
##
## SE USA ASÍ: `montar(mundo)` no crea nada; `poner(n)` con la cera de toda la vida,
## las veces que haga falta. La primera vez salen todas encendidas; después, las
## nuevas prenden una detrás de otra con un destello corto. Al empezar la noche de otra
## persona, `poner(n, true)`: las suyas no son de ahora y salen ya encendidas. Con menos
## cera que antes se quedan las que tocan.

const Nucleo := preload("res://cripta3d/mundo_cripta.gd")

## ---- LOS NÚMEROS DE TACTO (se preguntarán) ----
## Cuántas velas de una cera, y cuánta cera vale cada cirio gordo de después.
const CHICAS := 40
const CERA_DE_CIRIO := 5
## Lo que miden (radio y alto, en unidades del mundo: 1 = 100 px de mesa).
const RADIO_CHICA := 0.026
const ALTO_CHICA := 0.17
const RADIO_CIRIO := 0.05
const ALTO_CIRIO := 0.42
## El cirio recién empezado, en fracción de su alto entero.
const CIRIO_MINIMO := 0.45
## Lo grande de la llama de cada una (su alto) y del charco de luz del suelo (su
## radio), en unidades del mundo por cada unidad de tamaño.
const LLAMA_CHICA := 1.0
const LLAMA_CIRIO := 1.7
## Lo que tarda en prender una nueva y lo que espera a la anterior (s). Si llegan
## de golpe más de `DE_UNA_EN_UNA`, salen ya encendidas.
const T_PRENDER := 0.9
const T_ENTRE := 0.22
const DE_UNA_EN_UNA := 12

## ---- LOS SITIOS ----
## El suelo de la sala. Junto a la mesa hay losas sueltas que sobresalen hasta 2 cm
## (`arquitectura.gd`): por debajo de ellas, el charco de luz salía cortado.
const Y := Nucleo.Y_SALA + 0.021
## Cada zona: la esquina de la rejilla, el paso y cuántas columnas y filas, dónde va
## la primera, cuántas se cogen, y lo que se puede desviar cada una de su casilla.
## Las chicas: con x menor que 5,4 las tapa el borde de la mesa; con x mayor que 6,3
## se salen de la pantalla cuando la bola va por la izquierda.
const ZONA_CHICAS := {"x": 5.44, "z": 9.36, "paso": Vector2(0.165, 0.19), "columnas": 6,
	"filas": 10, "primera": Vector2(5.76, 10.12), "desvio": 0.032}
const ZONA_CIRIOS := {"x": 5.62, "z": 3.55, "paso": Vector2(0.42, 0.5), "columnas": 4,
	"filas": 8, "primera": Vector2(5.95, 4.4), "desvio": 0.08}
## Los cirios de la izquierda son los de la derecha vistos en un espejo por el eje
## de la mesa (x = 2).
const EJE_X := 2.0
## Lo que ya hay en el suelo (x, z, y a qué distancia no se pone nada): el brasero
## de pie y el candelabro de la derecha.
const OCUPADO: Array[Vector3] = [Vector3(6.1, 9.0, 0.42), Vector3(6.25, 11.3, 0.3)]

const _CERA := "
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// La cera: sin luces de la sala (el rincón está a oscuras). La alumbra su llama:
// clara y tibia arriba, donde la cera deja pasar la luz, y parda abajo.
uniform vec3 arriba : source_color = vec3(1.0, 0.74, 0.47);
uniform vec3 abajo : source_color = vec3(0.42, 0.25, 0.15);
varying float v_alto;
varying float v_viva;
void vertex() {
	v_alto = UV2.x;
	v_viva = INSTANCE_CUSTOM.z;
}
void fragment() {
	float canto = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	vec3 c = mix(abajo * 0.55, arriba, smoothstep(0.25, 1.0, v_alto));
	ALBEDO = c * mix(0.55, 1.0, canto) * mix(0.12, 0.50, v_viva);
}
"

const _FUEGO := "
shader_type spatial;
render_mode blend_add, unshaded, cull_disabled, depth_draw_never, shadows_disabled,
	skip_vertex_transform, fog_disabled;
// La llama (una lámina que mira a la cámara) y el charco de luz del suelo (otra,
// tumbada). UV2.x dice cuál: 0 la llama, 1 el charco. INSTANCE_CUSTOM: x la fase,
// y el tamaño, z cuánto arde (0..1), w el destello al prender (0..1).
uniform vec3 borde : source_color = vec3(1.0, 0.42, 0.12);
uniform vec3 cuerpo : source_color = vec3(1.0, 0.70, 0.32);
uniform vec3 nucleo : source_color = vec3(1.0, 0.93, 0.74);
uniform float energia = 1.45;
uniform vec3 suelo : source_color = vec3(1.0, 0.66, 0.34);
uniform float charco = 0.16;
varying float v_charco;
varying float v_fase;
varying float v_viva;
varying float v_golpe;
void vertex() {
	v_charco = UV2.x;
	v_fase = INSTANCE_CUSTOM.x;
	v_viva = INSTANCE_CUSTOM.z;
	v_golpe = INSTANCE_CUSTOM.w;
	float t = INSTANCE_CUSTOM.y;
	vec3 p;
	if (UV2.x > 0.5) {
		p = MODEL_MATRIX[3].xyz + vec3(VERTEX.x, 0.004, VERTEX.y) * 0.34 * t * (1.0 + v_golpe * 0.8);
	} else {
		vec3 punta = (MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 1.0)).xyz;
		vec3 a_cam = normalize(INV_VIEW_MATRIX[3].xyz - punta);
		vec3 lado = cross(vec3(0.0, 1.0, 0.0), a_cam);
		float de_lado = length(lado);
		lado = normalize(mix(INV_VIEW_MATRIX[0].xyz, lado / max(de_lado, 1e-4), smoothstep(0.08, 0.3, de_lado)));
		vec3 sube = normalize(cross(a_cam, lado));
		float crece = t * mix(0.3, 1.0, v_viva) * (1.0 + v_golpe * 0.7)
				* (1.0 + 0.035 * sin(TIME * 2.1 + v_fase * 6.283));
		p = punta + (lado * VERTEX.x * 0.080 + sube * (VERTEX.y * 0.135 - 0.018)) * crece;
	}
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	if (v_charco > 0.5) {
		float r = clamp(1.0 - length(q), 0.0, 1.0);
		ALBEDO = suelo * r * r * charco * v_viva * (1.0 + v_golpe * 2.5);
		ALPHA = 1.0;
	} else {
		// La lágrima ocupa el centro de la lámina; el resto es su halo.
		float y = clamp((UV.y - 0.12) / 0.80, 0.0, 1.0);
		float x = q.x - 0.10 * y * y * sin(TIME * 1.3 + v_fase * 9.0);
		float ancho = 0.95 * sqrt(y) * pow(1.0 - y, 0.85);
		float d = clamp(1.0 - abs(x) / max(ancho, 0.001), 0.0, 1.0);
		float dentro = step(0.12, UV.y) * step(UV.y, 0.92);
		vec3 c = mix(borde, cuerpo, smoothstep(0.0, 0.45, d));
		c = mix(c, nucleo, smoothstep(0.3, 0.85, d) * (1.0 - smoothstep(0.35, 0.8, y)));
		vec3 luz = c * smoothstep(0.0, 0.35, d) * dentro * energia;
		float halo = clamp(1.0 - length(vec2(q.x, (UV.y - 0.42) * 1.9)), 0.0, 1.0);
		luz += cuerpo * halo * halo * 0.16;
		ALBEDO = luz * v_viva * (1.0 + v_golpe * 0.6);
		ALPHA = 1.0;
	}
}
"

var _mundo: Node3D = null
var _nodo: MultiMeshInstance3D = null
var _mm: MultiMesh = null
## Los sitios, en orden (se calculan la primera vez que hacen falta).
var _sitios: Array[Vector3] = []
## La cera que se está enseñando; -1, todavía nadie ha dicho nada.
var _cera := -1
## La que se pidió antes de montar.
var _pendiente := -1
## El reloj de las que están prendiendo.
var _prende: Tween = null
## Cuántas velas se han escrito desde el principio (para las comprobaciones: encender
## una más escribe una, no todas).
var escritas := 0

func montar(mundo: Node3D) -> void:
	_mundo = mundo
	if _pendiente >= 0:
		poner(_pendiente)

## Cuánta cera se puede enseñar; con más, la sala se queda igual.
func cera_que_cabe() -> int:
	return CHICAS + (_los_sitios().size() - CHICAS) * CERA_DE_CIRIO

## Cuántas velas (chicas y cirios) tocan con `n` de cera.
func velas_de(n: int) -> int:
	if n <= CHICAS:
		return maxi(n, 0)
	return mini(CHICAS + ceili(float(n - CHICAS) / float(CERA_DE_CIRIO)), _los_sitios().size())

## Cuántas velas hay encendidas ahora.
func encendidas() -> int:
	return _mm.visible_instance_count if _mm != null else 0

## Dónde está la vela k (la primera es la 0): el pie, en el suelo.
func sitio(k: int) -> Vector3:
	return _los_sitios()[k]

## El dibujo (null con 0 de cera).
func nodo() -> MultiMeshInstance3D:
	return _nodo

## LA CERA DE TODA LA VIDA. Se puede llamar cuantas veces haga falta. Con `de_golpe`, las
## que falten salen ya encendidas (la noche de alguien que ya las tenía).
func poner(n: int, de_golpe: bool = false) -> void:
	n = maxi(n, 0)
	if _mundo == null:
		_pendiente = n
		return
	n = mini(n, cera_que_cabe())
	if n == _cera:
		if de_golpe:
			_acabar_de_prender()
		return
	var primera_vez := _cera < 0
	var antes := maxi(_cera, 0)
	_cera = n
	_acabar_de_prender()
	if n == 0 and _nodo == null:
		return
	if _nodo == null:
		_crear()
	var habia := velas_de(antes)
	var hay := velas_de(n)
	_mm.visible_instance_count = hay
	_nodo.visible = hay > 0
	# El cirio que estaba a medias (o el que ahora lo queda) cambia de alto.
	if habia > CHICAS and habia <= hay:
		_escribir(habia - 1, 1.0, 0.0)
	elif hay > CHICAS and hay < habia:
		_escribir(hay - 1, 1.0, 0.0)
	var nuevas := hay - habia
	if nuevas <= 0:
		return
	if primera_vez or de_golpe or nuevas > DE_UNA_EN_UNA or not _mundo.is_inside_tree():
		for k in range(habia, hay):
			_escribir(k, 1.0, 0.0)
		return
	for k in range(habia, hay):
		_escribir(k, 0.0, 0.0)
	_prende = _mundo.create_tween()
	_prende.tween_method(_prendiendo.bind(habia, hay), 0.0,
		T_PRENDER + T_ENTRE * float(nuevas - 1), T_PRENDER + T_ENTRE * float(nuevas - 1))

## Las que están prendiendo, a los `t` segundos: cada una espera a la anterior, sube
## deprisa y suelta un destello que se va.
func _prendiendo(t: float, desde: int, hasta: int) -> void:
	for k in range(desde, hasta):
		var f := clampf((t - T_ENTRE * float(k - desde)) / T_PRENDER, 0.0, 1.0)
		_fuego(k, smoothstep(0.0, 0.35, f), sin(PI * f) * (1.0 - f) * 1.6)

## Si llega más cera con velas a medio prender, esas se quedan ya encendidas.
func _acabar_de_prender() -> void:
	if _prende != null and _prende.is_valid() and _prende.is_running():
		_prende.custom_step(1000.0)
		_prende.kill()
	_prende = null

func _escribir(k: int, viva: float, golpe: float) -> void:
	escritas += 1
	var radio := RADIO_CHICA
	var alto := ALTO_CHICA * (0.80 + 0.40 * _dado(k, 3))
	if k >= CHICAS:
		var llena := clampi(_cera - CHICAS - (k - CHICAS) * CERA_DE_CIRIO, 1, CERA_DE_CIRIO)
		radio = RADIO_CIRIO
		alto = ALTO_CIRIO * (0.90 + 0.20 * _dado(k, 3)) * lerpf(CIRIO_MINIMO, 1.0,
			float(llena - 1) / float(maxi(CERA_DE_CIRIO - 1, 1)))
	_mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3(radio, alto, radio)), sitio(k)))
	_fuego(k, viva, golpe)

func _fuego(k: int, viva: float, golpe: float) -> void:
	_mm.set_instance_custom_data(k, Color(_dado(k, 4), LLAMA_CIRIO if k >= CHICAS else LLAMA_CHICA,
		viva, golpe))

# ------------------------------------------------------------------- los sitios

func _los_sitios() -> Array[Vector3]:
	if _sitios.is_empty():
		var chicas := _rejilla(ZONA_CHICAS)
		assert(chicas.size() >= CHICAS)
		_sitios.append_array(chicas.slice(0, CHICAS))
		var cirios := _rejilla(ZONA_CIRIOS)
		_sitios.append_array(cirios)
		for c in cirios:
			_sitios.append(Vector3(2.0 * EJE_X - c.x, c.y, c.z))
	return _sitios

## Las casillas de una zona, al tresbolillo y con su desvío, de la más cercana a la
## primera a la más lejana.
func _rejilla(zona: Dictionary) -> Array[Vector3]:
	var paso: Vector2 = zona["paso"]
	var primera: Vector2 = zona["primera"]
	var fichas: Array[Array] = []
	for f in int(zona["filas"]):
		for c in int(zona["columnas"]):
			var i := fichas.size() + 1000 * int(zona["filas"])
			var x := float(zona["x"]) + paso.x * (float(c) + (0.5 if f % 2 == 1 else 0.0)) \
				+ (_dado(i, 1) - 0.5) * 2.0 * float(zona["desvio"])
			var z := float(zona["z"]) + paso.y * float(f) + (_dado(i, 2) - 0.5) * 2.0 * float(zona["desvio"])
			var lejos := Vector2(x, z).distance_to(primera)
			for o in OCUPADO:
				if Vector2(x - o.x, z - o.y).length() < o.z:
					lejos = -1.0
			fichas.append([lejos, fichas.size(), Vector3(x, Y, z)])
	fichas = fichas.filter(func(a: Array) -> bool: return float(a[0]) >= 0.0)
	fichas.sort_custom(func(a: Array, b: Array) -> bool:
		return a[1] < b[1] if is_equal_approx(a[0], b[0]) else a[0] < b[0])
	var salen: Array[Vector3] = []
	for a in fichas:
		salen.append(a[2])
	return salen

## Un número fijo de 0 a 1 para la vela k: siempre el mismo, en cualquier equipo.
static func _dado(k: int, cual: int) -> float:
	var h := (k + 1) * 73856093 ^ (cual + 7) * 19349663
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xffff) / 65535.0

# -------------------------------------------------------------------- el dibujo

func _crear() -> void:
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = _malla()
	_mm.instance_count = _los_sitios().size()
	_mm.visible_instance_count = 0
	_nodo = MultiMeshInstance3D.new()
	_nodo.name = "VelasSala"
	_nodo.multimesh = _mm
	_nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Por debajo de y = 0: la cámara del reflejo la pintaría delante de todo.
	_nodo.layers = Nucleo.CAPA_BAJO_SUELO
	# La caja, de una vez y para todos los sitios: la llama se levanta en el
	# sombreador y la caja de la malla no la cubre.
	var caja := AABB(sitio(0), Vector3.ZERO)
	for s in _los_sitios():
		caja = caja.expand(s)
	caja = caja.grow(0.6)
	_nodo.custom_aabb = caja
	_mundo.add_child(_nodo)

## La vela entera: la cera (un cilindro algo más estrecho arriba, su tapa y el
## charco de cera del pie), de alto 1 y radio 1, y el fuego (la llama y la luz del
## suelo). Dos superficies, cada una con su sombreador.
func _malla() -> ArrayMesh:
	const LADOS := 8
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	# UV2.x lleva la claridad de la cera y, en el fuego, qué lámina es. No el color de
	# vértice: en un MultiMesh con dato propio y sin color, este motor lo da a cero.
	var marca := PackedVector2Array()
	var ind := PackedInt32Array()
	# Los anillos: [radio, alto, claridad, cuánto mira hacia arriba].
	var anillos: Array[Array] = [[2.1, 0.0, 0.18, 1.0], [1.15, 0.05, 0.30, 0.6], [1.0, 0.10, 0.05, 0.0],
		[0.92, 1.0, 0.95, 0.0], [0.92, 1.0, 1.0, 1.0], [0.0, 0.94, 1.0, 1.0]]
	for a in anillos:
		for i in LADOS:
			var g := TAU * float(i) / float(LADOS)
			var fuera := Vector3(cos(g), 0.0, sin(g))
			v.append(fuera * float(a[0]) + Vector3.UP * float(a[1]))
			n.append(fuera.lerp(Vector3.UP, float(a[3])).normalized())
			marca.append(Vector2(float(a[2]), 0.0))
	for a in anillos.size() - 1:
		for i in LADOS:
			var j := (i + 1) % LADOS
			var p := a * LADOS + i
			var q := a * LADOS + j
			ind.append_array([p, q, p + LADOS, q, q + LADOS, p + LADOS])
	var malla := ArrayMesh.new()
	_superficie(malla, v, n, marca, PackedVector2Array(), ind, _CERA)
	# El fuego: dos láminas de lado 1 (la llama, de pie; el charco, de -1 a 1).
	v = PackedVector3Array([Vector3(-0.5, 0, 0), Vector3(0.5, 0, 0), Vector3(0.5, 1, 0), Vector3(-0.5, 1, 0),
		Vector3(-1, -1, 0), Vector3(1, -1, 0), Vector3(1, 1, 0), Vector3(-1, 1, 0)])
	n = PackedVector3Array()
	marca = PackedVector2Array()
	for i in 8:
		n.append(Vector3.BACK)
		marca.append(Vector2(0.0 if i < 4 else 1.0, 0.0))
	var uv := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1),
		Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	_superficie(malla, v, n, marca, uv, PackedInt32Array([0, 2, 1, 0, 3, 2, 4, 6, 5, 4, 7, 6]), _FUEGO)
	return malla

func _superficie(malla: ArrayMesh, v: PackedVector3Array, n: PackedVector3Array, marca: PackedVector2Array,
		uv: PackedVector2Array, ind: PackedInt32Array, codigo: String) -> void:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV2] = marca
	if not uv.is_empty():
		arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = ind
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var sombreador := Shader.new()
	sombreador.code = codigo
	var m := ShaderMaterial.new()
	m.shader = sombreador
	malla.surface_set_material(malla.get_surface_count() - 1, m)
