extends RefCounted

## UNA NOCHE · LO QUE SE VE DEL CUENCO, DEL FUELLE Y DE LOS TRES GOLPES.
##
## Lo crea y lo mueve `mejoras.gd` en cuanto alguna de estas mejoras PUEDE SALIR esta noche (o se
## lleva); y de cada una, sus nodos no nacen si ESA no puede. Sin ellas no existe nada de esto.
## Como lo demás de `mejoras.gd`: planos lisos sin sombra, fuera del reflejo y sin colisión.
##
## NACEN ESCONDIDOS, Y SE ESTRENAN SIN QUE SE VEA (`_estrenar`). La primera vez que la tarjeta
## dibuja un sombreador lo tiene que preparar, y en un equipo que no lo ha visto nunca eso para el
## juego (medido el 23-dic: de 0,3 a 3 segundos el cuenco, 0,4 el soplo). Así pasa antes de sacar
## la bola y no al coger la mejora.
##
##   EL CUENCO        un cuenco dibujado en el suelo, debajo del hueco de las palas: con ORO
##                    dentro cuando está lleno, oscuro y vacío cuando se ha gastado. Se llena
##                    en `LLENA_S`; al gastarse (se ha perdido la bola y no se pierde nada) el
##                    oro da un fogonazo SIN moverse de ahí, y luego se va. Si esa bola ha
##                    apagado la vela no hay nada salvado: se va sin fogonazo.
##   LOS TRES GOLPES  tres marcas encima de su ficha, de abajo arriba: se enciende una por
##                    campanada, y en la tercera las tres a la vez, con una onda en la campana
##                    del suelo.
##   EL FUELLE        un soplo que entra en la campana del suelo cuando una entrada carga de más.
##
## Con la pausa llega `delta` 0: nada se mueve.

const Nucleo := preload("res://cripta3d/mundo_cripta.gd")
const MejorasNoche := preload("res://cripta3d/una_noche/mejoras_noche.gd")

const LAS_QUE_SE_VEN: Array[String] = ["cuenco", "tres_golpes", "fuelle"]

## ---- LOS NÚMEROS DE FORMA ----
## El cuenco: dónde (px de mesa: debajo de las puntas de las palas, que llegan a y ≈ 1230, y
## del listón de latón) y su radio.
const CUENCO := Vector2(200.0, 1273.0)
const CUENCO_RADIO := 25.0
const CUENCO_ALTO := 0.017
const LLENA_S := 0.6
## Al gastarse: el fogonazo, lo que el oro se queda ahí, y lo que tarda en irse.
const FOGONAZO_S := 0.55
const SE_QUEDA_S := 0.7
const SE_VACIA_S := 0.8
## Las marcas de los tres golpes: la primera, por encima del centro de su ficha; su paso y su
## tamaño (unidades del candelero), y lo que duran las tres encendidas.
const MARCA_Y := 0.050
const MARCA_PASO := 0.030
const MARCA_TAM := 0.026
const MARCA_DESTELLO_S := 0.9
## El soplo y la onda, en las dos campanas del suelo (`disco.gd`): su radio (en radios del disco)
## y lo que duran.
const DISCOS: Array[Vector3] = [Vector3(200.0, 1128.0, 66.0), Vector3(188.0, 456.0, 38.0)]
const SOPLO_RADIO := 1.45
const SOPLO_ALTO := 0.021
const SOPLO_S := 0.55
const ONDA_S := 0.80
const FUERZA_SOPLO := 1.0
const FUERZA_ONDA := 2.0

## El cuenco, visto como lo ve la cámara (de frente y desde arriba): la boca con su borde, la
## panza por debajo y el pie; dentro, el bronce en sombra y, según `nivel`, el montón de oro.
const SOMBREADOR_CUENCO := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 color = vec3(0.1, 0.8, 1.0);
uniform float nivel = 0.0;
uniform float destello = 0.0;
uniform float luz = 1.0;
uniform float se_ve = 1.0;
const vec2 BOCA = vec2(0.0, -0.30);
const vec2 BOCA_R = vec2(0.90, 0.46);
float azar(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}
// Las monedas: discos repartidos en una rejilla torcida, cada uno con su luz.
float monedas(vec2 p) {
	float v = 0.70;
	for (int k = 0; k < 2; k++) {
		vec2 g = p * (5.0 + float(k)) + vec2(float(k) * 3.7, float(k) * 1.9);
		vec2 c = floor(g);
		vec2 o = fract(g) - vec2(0.5) + (vec2(azar(c), azar(c + 7.3)) - vec2(0.5)) * 0.35;
		float d = length(o * vec2(1.0, 1.35));
		v = mix(v, 0.70 + 0.65 * azar(c + 3.1) - 0.45 * smoothstep(0.24, 0.38, d), 1.0 - smoothstep(0.38, 0.44, d));
	}
	return v;
}
void fragment() {
	vec2 q = (UV - vec2(0.5)) * 2.0;
	float suave = fwidth(q.x) * 1.2 + 0.006;
	float boca = length((q - BOCA) / BOCA_R);
	// La panza: media elipse por debajo de la boca, y un pie corto.
	float panza = length((q - BOCA) / vec2(0.90, 1.02));
	float cuerpo = (1.0 - smoothstep(1.0 - suave, 1.0 + suave, panza)) * step(BOCA.y, q.y);
	float pie = (1.0 - smoothstep(0.30, 0.30 + suave, abs(q.x))) * step(0.5, q.y) * (1.0 - smoothstep(0.80, 0.80 + suave, q.y));
	float a = max(max(cuerpo, pie), 1.0 - smoothstep(1.0 - suave, 1.0 + suave, boca));
	// Por fuera: bronce, con la luz a la izquierda y arriba.
	float lado = clamp(0.5 - 0.55 * q.x - 0.35 * q.y, 0.0, 1.0);
	vec3 c = mix(vec3(0.055, 0.030, 0.014), vec3(0.42, 0.25, 0.10), lado * lado);
	c += vec3(0.30, 0.22, 0.12) * (1.0 - smoothstep(0.0, 0.16, length((q - vec2(-0.46, 0.18)) * vec2(1.0, 0.7))));
	// Por dentro: la pared de atrás, en sombra arriba y clara abajo.
	float dentro = 1.0 - smoothstep(0.86 - suave, 0.86 + suave, boca);
	c = mix(c, mix(vec3(0.030, 0.018, 0.010), vec3(0.16, 0.095, 0.045), smoothstep(-0.70, 0.12, q.y)), dentro);
	// El oro: un montón que sube del fondo de la boca y, lleno, asoma por encima.
	float n = clamp(nivel, 0.0, 1.0);
	float monton = length((q - vec2(0.0, mix(0.02, -0.34, n))) / (vec2(0.76, 0.46) * mix(0.30, 1.0, n)));
	float oro = (1.0 - smoothstep(1.0 - 2.0 * suave, 1.0 + suave, monton)) * smoothstep(0.0, 0.06, n);
	oro *= max(dentro, step(q.y, BOCA.y));
	vec3 de_oro = vec3(1.0, 0.60, 0.10) * monedas(q) * mix(1.25, 0.70, smoothstep(0.2, 1.0, monton));
	c = mix(c, de_oro * (1.15 + 1.6 * destello) + vec3(0.5, 0.35, 0.10) * destello, oro);
	a = max(a, oro);
	// El borde de la boca, con el color de la mejora (por delante del oro solo en la mitad de abajo).
	float borde = 1.0 - smoothstep(0.05, 0.05 + 2.0 * suave, abs(boca - 0.94));
	borde *= max(1.0 - oro, step(BOCA.y, q.y));
	c = mix(c, vec3(0.30, 0.20, 0.10) + color * 0.45, borde);
	ALBEDO = c * luz;
	ALPHA = a * se_ve;
}
"""

## El soplo (hacia dentro, a jirones) y la onda (hacia fuera, tres aros). `u`, de 0 a 1.
const SOMBREADOR_SOPLO := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 color = vec3(1.0);
uniform float fuerza = 1.0;
uniform float u = 0.0;
uniform float fuera = 0.0;
void fragment() {
	vec2 q = (UV - vec2(0.5)) * 2.0;
	float d = length(q);
	float ang = atan(q.y, q.x);
	float a;
	if (fuera > 0.5) {
		a = 0.0;
		for (int k = 0; k < 3; k++) {
			float r = 0.15 + 0.85 * u - 0.17 * float(k);
			a += (1.0 - smoothstep(0.0, 0.055, abs(d - r))) * step(0.02, r) * (1.0 - 0.25 * float(k));
		}
	} else {
		float r = mix(0.95, 0.12, u);
		// La cabeza del soplo y su cola, que se queda por fuera.
		float cola = smoothstep(r - 0.05, r, d) * (1.0 - smoothstep(r, r + 0.42, d));
		float jirones = 0.5 + 0.5 * sin(ang * 9.0 + d * 7.0 + 1.3 * sin(ang * 4.0));
		a = cola * mix(0.25, 1.0, jirones * jirones);
	}
	a *= smoothstep(0.0, 0.10, u) * (1.0 - smoothstep(0.65, 1.0, u)) * (1.0 - smoothstep(0.90, 1.0, d));
	ALBEDO = color * fuerza;
	ALPHA = clamp(a, 0.0, 1.0);
}
"""

## `mejoras.gd`, que presta sus luces lisas y la percha del candelero. Sin agarrarlo: él ya
## tiene esto cogido, y si se cogieran los dos no se soltarían nunca (ni al cerrar la escena).
var _ref_casa: WeakRef = null
var _casa: Object:
	get:
		return _ref_casa.get_ref() if _ref_casa != null else null
var _mundo: Node3D
var _cuenco: MeshInstance3D = null
var _marcas: Array[MeshInstance3D] = []
var _soplos: Array[MeshInstance3D] = []
var _ondas: Array[MeshInstance3D] = []
## El oro que se ve (0 a 1), cómo estaba el cuenco y s desde que se gastó (< 0: no).
var _nivel := 0.0
var _lleno_antes := false
var _t_gasta := -1.0
## s desde la última tercera campanada (marcas y onda) y desde el último soplo; < 0, no hay.
var _t_tercera := -1.0
var _t_soplo := -1.0
## código → su sombreador: los dos soplos y las dos ondas llevan el mismo.
var _sombreadores: Dictionary = {}
## Las copias que se están dibujando por primera vez, y los fotogramas que les quedan.
const ESTRENO_CUADROS := 3
var _estrenos: Array[MeshInstance3D] = []
var _estreno_queda := 0

## ¿Se lleva, o puede salir esta noche, alguna de las que se ven aquí?
static func hace_falta(m: Object) -> bool:
	for mejora in LAS_QUE_SE_VEN:
		if _puede(m, mejora):
			return true
	return false

static func _puede(m: Object, mejora: String) -> bool:
	return bool(m.call("tiene", mejora)) or bool(m.call("puede_salir", mejora))

func montar(casa: Object, mundo: Node3D) -> void:
	_ref_casa = weakref(casa)
	_mundo = mundo

## Una mejora acaba de actuar.
func actua(mejora: String) -> void:
	match mejora:
		"tres_golpes":
			_t_tercera = 0.0
		"fuelle":
			_t_soplo = 0.0

## Con la noche fuera, o al empezar otra: lo que estaba a medias no vuelve.
func olvidar() -> void:
	_nivel = 0.0
	_lleno_antes = false
	_t_gasta = -1.0
	_t_tercera = -1.0
	_t_soplo = -1.0

func actualizar(m: Object, delta: float) -> void:
	var compensa := float(_mundo.call("luz_compensada")) if _mundo.has_method("luz_compensada") else 1.0
	_correr_estrenos()
	_crear_lo_que_falte(m)
	_poner_cuenco(m, delta, compensa)
	_poner_marcas(m, delta, compensa)
	_t_soplo = _correr(_soplos, _t_soplo, SOPLO_S, delta, FUERZA_SOPLO * compensa)
	if _t_tercera > ONDA_S:
		_correr(_ondas, -1.0, ONDA_S, 0.0, 0.0)
	else:
		_correr(_ondas, _t_tercera, ONDA_S, 0.0, FUERZA_ONDA * compensa)

# ---------------------------------------------------------------- crear y estrenar

func _crear_lo_que_falte(m: Object) -> void:
	if _cuenco == null and _puede(m, "cuenco"):
		_cuenco = _plano("MejoraCuenco", CUENCO, CUENCO_RADIO, CUENCO_ALTO, SOMBREADOR_CUENCO)
		_color(_cuenco, "cuenco")
		_estrenar(_cuenco)
	if _soplos.is_empty() and _puede(m, "fuelle"):
		_soplos = _crear_en_los_discos("MejoraSoplo", "fuelle", 0.0)
	if _marcas.is_empty() and _puede(m, "tres_golpes"):
		for k in 3:
			_marcas.append(_casa.call("_luz", "MejoraMarca%d" % k, Vector2.ONE * MARCA_TAM, false, 0.0, _mundo))
		_ondas = _crear_en_los_discos("MejoraOnda", "tres_golpes", 1.0)

## Dibuja `mi` unos fotogramas en su sitio y a su tamaño, pero sin que ponga nada en la imagen:
## es una copia (así lo suyo puede seguir escondido) con la fuerza a cero. Tiene que ser en su
## sitio: lo que se prepara depende también de las luces que le tocan.
func _estrenar(mi: MeshInstance3D) -> void:
	var copia := MeshInstance3D.new()
	copia.name = "Estreno_" + String(mi.name)
	copia.mesh = mi.mesh
	var mat := (mi.material_override as ShaderMaterial).duplicate() as ShaderMaterial
	mat.set_shader_parameter("se_ve", 0.0)
	mat.set_shader_parameter("fuerza", 0.0)
	copia.material_override = mat
	copia.cast_shadow = mi.cast_shadow
	copia.layers = mi.layers
	copia.transform = mi.transform
	_mundo.add_child(copia)
	_estrenos.append(copia)
	_estreno_queda = ESTRENO_CUADROS

func _correr_estrenos() -> void:
	if _estrenos.is_empty():
		return
	_estreno_queda -= 1
	if _estreno_queda <= 0:
		soltar_estrenos()

func soltar_estrenos() -> void:
	for copia in _estrenos:
		if is_instance_valid(copia):
			copia.queue_free()
	_estrenos.clear()

# ---------------------------------------------------------------- el cuenco

func _poner_cuenco(m: Object, delta: float, compensa: float) -> void:
	if _cuenco == null:
		return
	var si := bool(m.call("tiene", "cuenco"))
	_cuenco.visible = si
	if not si:
		_nivel = 0.0
		_lleno_antes = false
		_t_gasta = -1.0
		return
	var lleno := bool(m.get("cuenco_lleno"))
	if lleno:
		_t_gasta = -1.0
		_nivel = move_toward(_nivel, 1.0, delta / LLENA_S)
	else:
		if _lleno_antes:
			_t_gasta = SE_QUEDA_S if bool(_casa.call("noche_acabada")) else 0.0
			_nivel = 1.0
		if _t_gasta >= 0.0:
			_t_gasta += delta
			_nivel = 1.0 - smoothstep(0.0, 1.0, clampf((_t_gasta - SE_QUEDA_S) / SE_VACIA_S, 0.0, 1.0))
			if _nivel <= 0.0:
				_t_gasta = -1.0
	_lleno_antes = lleno
	var mat := _cuenco.material_override as ShaderMaterial
	mat.set_shader_parameter("nivel", _nivel)
	mat.set_shader_parameter("destello", destello_cuenco())
	mat.set_shader_parameter("luz", compensa)

## El fogonazo del oro al gastarse (0 a 1).
func destello_cuenco() -> float:
	return 0.0 if _t_gasta < 0.0 else 1.0 - clampf(_t_gasta / FOGONAZO_S, 0.0, 1.0)

# ---------------------------------------------------------------- los tres golpes

func _poner_marcas(m: Object, delta: float, compensa: float) -> void:
	var si := bool(m.call("tiene", "tres_golpes"))
	if _t_tercera >= 0.0:
		_t_tercera += delta
		if _t_tercera > maxf(MARCA_DESTELLO_S, ONDA_S):
			_t_tercera = -1.0
	var percha: Node3D = _casa.call("_percha")
	var cual := (m.get("cogidas") as Array).find("tres_golpes")
	var van := int(m.get("golpes_tres"))
	# La tercera: las tres a la vez, y se van apagando.
	var fogonazo := 0.0 if _t_tercera < 0.0 else 1.0 - clampf(_t_tercera / MARCA_DESTELLO_S, 0.0, 1.0)
	for k in _marcas.size():
		var mi := _marcas[k]
		mi.visible = si and cual >= 0 and bool(_casa.call("_colgar", mi, percha))
		if not mi.visible:
			continue
		var encendida := k < van
		mi.transform = Transform3D(Basis.from_scale(Vector3.ONE * (1.0 + 0.2 * fogonazo)),
			(_casa.call("sitio_ficha", cual) as Vector3) + Vector3(0.0, MARCA_Y + MARCA_PASO * k, 0.0))
		var mat := mi.material_override as ShaderMaterial
		# Sin dar, un arito apagado (se ve que son tres); dada, un punto de luz.
		mat.set_shader_parameter("aro", 0.0 if encendida or fogonazo > 0.0 else 0.55)
		mat.set_shader_parameter("nucleo", 0.55)
		var luce := 2.0 if encendida else 0.30
		_casa.call("_pintar", mi, MejorasNoche.color_de("tres_golpes"), maxf(luce, 4.0 * fogonazo) * compensa)

# ---------------------------------------------------------------- en la campana del suelo

func _crear_en_los_discos(nombre: String, mejora: String, fuera: float) -> Array[MeshInstance3D]:
	var salen: Array[MeshInstance3D] = []
	for k in DISCOS.size():
		var mi := _plano("%s%d" % [nombre, k], Vector2(DISCOS[k].x, DISCOS[k].y), DISCOS[k].z * SOPLO_RADIO,
			SOPLO_ALTO, SOMBREADOR_SOPLO)
		_color(mi, mejora)
		(mi.material_override as ShaderMaterial).set_shader_parameter("fuera", fuera)
		_estrenar(mi)
		salen.append(mi)
	return salen

## Pone los planos en su momento `t` y devuelve el siguiente (< 0 al acabar).
func _correr(planos: Array[MeshInstance3D], t: float, dura: float, delta: float, fuerza: float) -> float:
	if t >= 0.0:
		t += delta
		if t > dura:
			t = -1.0
	for mi in planos:
		mi.visible = t >= 0.0
		if mi.visible:
			var mat := mi.material_override as ShaderMaterial
			mat.set_shader_parameter("u", clampf(t / dura, 0.0, 1.0))
			mat.set_shader_parameter("fuerza", fuerza)
	return t

# ---------------------------------------------------------------- montar

## Un plano tumbado en el suelo con el sombreador de ese código.
func _plano(nombre: String, centro: Vector2, radio: float, alto: float, codigo: String) -> MeshInstance3D:
	var mi: MeshInstance3D = _casa.call("_luz", nombre, Vector2.ONE * radio * 2.0 * Nucleo.E, true, 0.0, _mundo)
	if not _sombreadores.has(codigo):
		var sh := Shader.new()
		sh.code = codigo
		_sombreadores[codigo] = sh
	var mat := ShaderMaterial.new()
	mat.shader = _sombreadores[codigo]
	mi.material_override = mat
	mi.position = Vector3(centro.x * Nucleo.E, float(_mundo.call("altura_en", centro)) + alto, centro.y * Nucleo.E)
	return mi

static func _color(mi: MeshInstance3D, mejora: String) -> void:
	var c := MejorasNoche.color_de(mejora)
	(mi.material_override as ShaderMaterial).set_shader_parameter("color", Vector3(c.r, c.g, c.b))

# ---------------------------------------------------------------- preguntas

## El cuenco si se ve, o null; y el oro que enseña (0 a 1).
func cuenco() -> MeshInstance3D:
	return _cuenco if _cuenco != null and _cuenco.is_visible_in_tree() else null

func oro() -> float:
	return _nivel

## Las marcas de los tres golpes que se ven, de abajo arriba.
func marcas() -> Array[MeshInstance3D]:
	return _vistos(_marcas)

func soplos() -> Array[MeshInstance3D]:
	return _vistos(_soplos)

func ondas() -> Array[MeshInstance3D]:
	return _vistos(_ondas)

static func _vistos(planos: Array[MeshInstance3D]) -> Array[MeshInstance3D]:
	var a: Array[MeshInstance3D] = []
	for mi in planos:
		if mi.is_visible_in_tree():
			a.append(mi)
	return a
