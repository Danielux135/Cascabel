extends RefCounted

## MESA GRANDE · MÓDULO EXTRA «abside» · LA SALA DE ARRIBA.
##
## Lo que la mesa grande tiene y la de siempre no, y que ningún módulo de
## siempre dibuja. Se monta DESPUÉS de los ocho de siempre (`mundo_grande.gd`,
## lista `EXTRA`), así que puede leer lo que ellos dejaron.
##
## QUÉ MONTA
##   · LA LUZ DE LOS INCENSARIOS. «piezas» pone UNA luz para todos los bumpers,
##     en su posición media (su regla 8). Con un racimo en cada planta esa media
##     cae entre los dos, encima del murete, y no alumbra a ninguno. Aquí se
##     devuelve esa luz a la media de los de la NAVE (los braseros) y se pide
##     otra con `mundo.luz_fuego` para los de ARRIBA (los incensarios), que se
##     aviva cuando se golpea uno de ellos.
##   · EL RELLENO DE LAS PALAS DEL ÁBSIDE: un foco tenue y cálido, como el de la
##     nave («entorno», `_montar_fuegos`), que cae sobre las dos palas de arriba.
##     No parpadea: es la suma de los fuegos de alrededor.
##
## EL SUELO de la sala nueva NO está aquí: es el mismo suelo de la nave,
## estirado (`grande/mundo/suelo.gd`). Dos suelos en el mismo plano y = 0
## pelean o dejan raya; uno solo no tiene junta y refleja igual.
##
## LUCES QUE AÑADE: una omni de fuego (los incensarios) y un foco. Las 8 por
## malla de Compatibility: el suelo va en trozos de ~1,3 u (ver «suelo»).

const Nucleo := preload("res://cripta3d/mundo_cripta.gd")

## Lo que separa una planta de otra: el arco viejo tiene la cumbre en y = 570.
## Un bumper por encima es de arriba (incensario); por debajo, de la nave.
const Y_ENTRE_PLANTAS := 570.0

## La luz de los incensarios. «entorno» multiplica por 0,5 todo fuego con z < 7
## (`MULT_ABSIDE`): 3,4 pedidos son 1,7 de verdad, como los braseros (1,6). Con
## 2,6 (1,3) y el foco a 7 la sala de arriba salía a 25 de luminancia contra 53
## de la nave, en la toma de pájaro.
const LUZ_INCENSARIOS := 3.4
const ALCANCE_INCENSARIOS := 2.6
const Y_LUZ := 0.6
## Adelantada hacia las palas de arriba (en z, hacia el jugador), como la de los
## braseros (`piezas.ADELANTO_LUZ`).
const ADELANTO_LUZ := 0.35
## Los mismos números que «piezas» (`Y_LUZ_BRASEROS`, `ADELANTO_LUZ`): la luz de
## los braseros vuelve exactamente a donde la pondría con un solo racimo.
const Y_LUZ_BRASEROS := 0.6
const ADELANTO_BRASEROS := 0.3

## LOS SUMIDEROS. Son túneles sin boca: la mesa mete la bola a mano cuando entra
## en un rincón del lomo del arco viejo (`mesa_grande.gd`, `_desalojar_arena`:
## fuera de la elipse vieja, 600 < y < 700 y x < 90 o x > 310), y ningún módulo
## de siempre los dibuja (son los raíles 8 y 9: «railes» solo dibuja 8). Sin una
## boca a la vista la bola se esfumaba en el rincón y aparecía abajo de la nada.
## Aquí van cuatro pozos con aro de hierro: uno en cada rincón (donde se la
## traga) y uno en cada salida (de donde sale). Nombres de los raíles en la mesa:
const SUMIDEROS: Array[String] = ["sumidero_izq", "sumidero_der"]
## Dónde se traga la bola cada rincón: el centro de la cuña entre la banda, la
## elipse vieja y la raya y = 600 (en y = 628 la cuña va de x = 20 a 46).
const BOCA_RINCON_IZQ := Vector2(34.0, 616.0)
const BOCA_RINCON_DER := Vector2(366.0, 616.0)
## El pozo: un pelo más que la bola (radio 9), y el aro de hierro alrededor.
const R_POZO := 12.0
const R_ARO := 16.5
const ALTO_ARO := 0.014
## Lo que encoge el pozo de salida que cae en un carril estrecho.
const ESCALA_SALIDA_CARRIL := 0.75
## Lo que se hunde la garganta de hollín hacia dentro del pozo, en px.
const GARGANTA := 4.0
## Las alturas: a ras de suelo, por encima de la losa para no pelear con ella.
const Y_POZO := 0.0012
const Y_GARGANTA := 0.009

## El foco de las palas del ábside: desde dónde y hacia dónde (unidades 3D).
const FOCO_DESDE := Vector3(2.0, 3.2, 8.2)
const FOCO_HACIA := Vector3(2.0, 0.0, 4.45)
## Con 16 y un alcance de 6 (las palas a 4,9 del foco, el 82 % del alcance: la
## caída se comía casi la mitad), la caja de las palas del ábside salía a 31 de
## luminancia media con la cámara de juego, contra 52 la de la nave (ráfaga
## jugando sola, verif_vis/analisis_r1.txt): lo que manda la decisión 5 de
## «entorno» —la zona de palas, lo más legible— no se cumplía arriba. El de la
## nave es 22 con alcance 9 y las palas a 4,4.
const FOCO_ENERGIA := 24.0
const FOCO_ALCANCE := 8.0
const FOCO_ANGULO := 38.0

var _mundo: Nucleo
var _mesa: Object
var _luz_incensarios: OmniLight3D = null
var _foco: SpotLight3D = null

func montar(mundo: Node3D) -> void:
	_mundo = mundo as Nucleo
	_mesa = _mundo.mesa
	_repartir_luz_bumpers()
	_montar_foco()
	_montar_sumideros()
	if "--medir-abside" in OS.get_cmdline_user_args():
		_contar_luces.call_deferred()

func actualizar(_delta: float) -> void:
	pass

## LAS LUCES DE CADA MALLA (solo con `-- --medir-abside`). Compatibility aplica
## como mucho 8 por malla y las que sobran se quedan fuera SIN avisar. Cuenta,
## para cada malla del mundo, cuántas omni y focos visibles la alcanzan (por
## caja), y dice cuántas pasan de 8 y dónde. Lo de arriba (z < 7,5) aparte.
func _contar_luces() -> void:
	var luces: Array[Node] = _mundo.find_children("*", "Light3D", true, false)
	var mallas: Array[Node] = _mundo.find_children("*", "GeometryInstance3D", true, false)
	var peor := 0
	var peor_arriba := 0
	var pasadas := 0
	var pasadas_arriba := 0
	for n: Node in mallas:
		var gi := n as GeometryInstance3D
		if not gi.is_visible_in_tree():
			continue
		var caja := gi.global_transform * gi.get_aabb()
		var cuenta := 0
		for l: Node in luces:
			var luz := l as Light3D
			if not luz.visible or luz is DirectionalLight3D:
				continue
			var r := 0.0
			if luz is OmniLight3D:
				r = (luz as OmniLight3D).omni_range
			elif luz is SpotLight3D:
				r = (luz as SpotLight3D).spot_range
			if caja.intersects(AABB(luz.global_position - Vector3.ONE * r, Vector3.ONE * r * 2.0)):
				cuenta += 1
		var arriba := caja.get_center().z < 7.5
		peor = maxi(peor, cuenta)
		if cuenta > 8:
			pasadas += 1
		if arriba:
			peor_arriba = maxi(peor_arriba, cuenta)
			if cuenta > 8:
				pasadas_arriba += 1
				print("ÁBSIDE: %s toca %d luces (caja %s)" % [gi.name, cuenta, str(caja)])
	print("ÁBSIDE: %d luces, %d mallas; la que más toca, %d (arriba %d); con más de 8: %d (arriba %d)" % [
		luces.size(), mallas.size(), peor, peor_arriba, pasadas, pasadas_arriba])

# ------------------------------------------------------- la luz de los bumpers

func _repartir_luz_bumpers() -> void:
	var abajo := Vector2.ZERO
	var arriba := Vector2.ZERO
	var n_abajo := 0
	var n_arriba := 0
	for b: Vector2 in _mundo.mesa.bumpers:
		if b.y < Y_ENTRE_PLANTAS:
			arriba += b
			n_arriba += 1
		else:
			abajo += b
			n_abajo += 1
	if n_arriba == 0:
		return
	# La de «piezas», de vuelta a los braseros.
	var piezas: Object = _mundo.modulo("piezas")
	if piezas != null and n_abajo > 0:
		var luz: Variant = piezas.get("_luz_braseros")
		if luz is OmniLight3D and is_instance_valid(luz):
			(luz as OmniLight3D).position = _mundo.a3(abajo / float(n_abajo), Y_LUZ_BRASEROS) \
				+ Vector3(0.0, 0.0, ADELANTO_BRASEROS)
	_luz_incensarios = _mundo.luz_fuego(
		_mundo.a3(arriba / float(n_arriba), Y_LUZ) + Vector3(0.0, 0.0, ADELANTO_LUZ),
		LUZ_INCENSARIOS, ALCANCE_INCENSARIOS)
	_mundo.mesa.bumper_golpeado.connect(_al_golpear_bumper)

func _al_golpear_bumper(punto: Vector2, _fuerza: float) -> void:
	if punto.y < Y_ENTRE_PLANTAS and _luz_incensarios != null:
		_mundo.avivar(_luz_incensarios, 1.0)

# ------------------------------------------------------------- los sumideros

func _montar_sumideros() -> void:
	var hierro: Material = _mundo.mat.dame("hierro", {"vertice": true, "escala": 0.35})
	var carbon: Material = _mundo.mat.dame("carbon", {"vertice": true})
	var rincones := {"sumidero_izq": BOCA_RINCON_IZQ, "sumidero_der": BOCA_RINCON_DER}
	for r: Rampa in _mundo.mesa.rampas:
		if not SUMIDEROS.has(r.nombre):
			continue
		# El rincón: en el suelo del ábside.
		_boca(rincones[r.nombre], 0.0, hierro, carbon)
		# La salida: en la nave, a la altura de la capa por la que sale (el derecho
		# sale SOBRE EL CORO, a la altura de la tribuna).
		# El izquierdo sale en la boca del carril de la pala izquierda, entre la
		# guía y la goma (26 px de hueco): con el aro entero (33 px) pisaba la
		# goma. Allí va más pequeño; el pozo sigue siendo del ancho de la bola.
		var sale := r.puntos[r.puntos.size() - 1]
		var escala := ESCALA_SALIDA_CARRIL if r.nombre == "sumidero_izq" else 1.0
		_boca(sale, _mundo.altura_capa(r.capa_salida), hierro, carbon, escala)

## Un pozo con su aro: el negro del fondo, una garganta de hollín que baja del
## aro al pozo (es lo que hace que el negro se lea hondo y no pegado) y el aro de
## hierro con ocho remaches. Dos mallas: hierro y carbón.
func _boca(c: Vector2, h: float, hierro: Material, carbon: Material,
		escala := 1.0) -> void:
	var r_pozo := R_POZO * escala
	var r_aro := R_ARO * escala
	var garganta := GARGANTA * escala
	var lados := 28
	var st_c := SurfaceTool.new()
	st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hondo := Color(0.04, 0.0, 0.0)
	var claro := Color(0.45, 0.2, 0.0)
	var r_fondo := r_pozo - garganta
	for i in lados:
		var a0 := TAU * float(i) / float(lados)
		var a1 := TAU * float(i + 1) / float(lados)
		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		# El fondo.
		_tri(st_c, _mundo.a3(c, h + Y_POZO), _mundo.a3(c + d0 * r_fondo, h + Y_POZO),
			_mundo.a3(c + d1 * r_fondo, h + Y_POZO), Vector3.UP, hondo, hondo, hondo)
		# La garganta, del borde del aro al fondo.
		var n0 := (Vector3(-d0.x, 0.0, -d0.y) + Vector3.UP * 0.5).normalized()
		var arriba0 := _mundo.a3(c + d0 * r_pozo, h + Y_GARGANTA)
		var arriba1 := _mundo.a3(c + d1 * r_pozo, h + Y_GARGANTA)
		var abajo0 := _mundo.a3(c + d0 * r_fondo, h + Y_POZO)
		var abajo1 := _mundo.a3(c + d1 * r_fondo, h + Y_POZO)
		_tri(st_c, arriba0, arriba1, abajo1, n0, claro, claro, hondo)
		_tri(st_c, arriba0, abajo1, abajo0, n0, claro, hondo, hondo)
	_colgar(st_c, carbon)

	# El aro: cara de fuera, canto biselado arriba y cara de dentro.
	var st_h := SurfaceTool.new()
	st_h.begin(Mesh.PRIMITIVE_TRIANGLES)
	var al_aire := Color(1.0, 0.25, 0.0)
	var canto := Color(1.0, 0.9, 0.0)
	var pie := Color(0.35, 0.1, 0.0)
	var bisel := 1.6
	for i in lados:
		var a0 := TAU * float(i) / float(lados)
		var a1 := TAU * float(i + 1) / float(lados)
		var d0 := Vector2(cos(a0), sin(a0))
		var d1 := Vector2(cos(a1), sin(a1))
		var f0 := Vector3(d0.x, 0.0, d0.y)
		var f1 := Vector3(d1.x, 0.0, d1.y)
		var y1 := h + ALTO_ARO
		var y_b := y1 - bisel * Nucleo.E * 0.5
		# Fuera, del suelo al bisel.
		_cuadro(st_h, _mundo.a3(c + d0 * r_aro, h - 0.002), _mundo.a3(c + d1 * r_aro, h - 0.002),
			_mundo.a3(c + d1 * r_aro, y_b), _mundo.a3(c + d0 * r_aro, y_b), f0, f1, pie, al_aire)
		# El bisel de fuera y el lomo.
		var b0 := (f0 + Vector3.UP).normalized()
		var b1 := (f1 + Vector3.UP).normalized()
		_cuadro(st_h, _mundo.a3(c + d0 * r_aro, y_b), _mundo.a3(c + d1 * r_aro, y_b),
			_mundo.a3(c + d1 * (r_aro - bisel), y1), _mundo.a3(c + d0 * (r_aro - bisel), y1),
			b0, b1, canto, canto)
		_cuadro(st_h, _mundo.a3(c + d0 * (r_aro - bisel), y1), _mundo.a3(c + d1 * (r_aro - bisel), y1),
			_mundo.a3(c + d1 * (r_pozo + bisel * 0.5), y1), _mundo.a3(c + d0 * (r_pozo + bisel * 0.5), y1),
			Vector3.UP, Vector3.UP, al_aire, al_aire)
		# Dentro, del lomo a la garganta.
		_cuadro(st_h, _mundo.a3(c + d0 * (r_pozo + bisel * 0.5), y1),
			_mundo.a3(c + d1 * (r_pozo + bisel * 0.5), y1),
			_mundo.a3(c + d1 * r_pozo, h + Y_GARGANTA), _mundo.a3(c + d0 * r_pozo, h + Y_GARGANTA),
			-f0, -f1, canto, pie)
	# Ocho remaches en el lomo.
	var r_mid := (r_aro + r_pozo) * 0.5
	for i in 8:
		var a := TAU * (float(i) + 0.5) / 8.0
		var q := c + Vector2(cos(a), sin(a)) * r_mid
		_remache(st_h, _mundo.a3(q, h + ALTO_ARO), 0.0035)
	_colgar(st_h, hierro)

## Un remache: una cúpula de seis lados.
func _remache(st: SurfaceTool, base: Vector3, r: float) -> void:
	var cima := base + Vector3.UP * r * 0.7
	for i in 6:
		var a0 := TAU * float(i) / 6.0
		var a1 := TAU * float(i + 1) / 6.0
		var p0 := base + Vector3(cos(a0), 0.0, sin(a0)) * r
		var p1 := base + Vector3(cos(a1), 0.0, sin(a1)) * r
		var n := ((p0 + p1) * 0.5 - base).normalized() + Vector3.UP
		_tri(st, p0, p1, cima, n.normalized(), Color(1.0, 0.7, 0.0), Color(1.0, 0.7, 0.0),
			Color(1.0, 1.0, 0.0))

func _colgar(st: SurfaceTool, material: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A ras de suelo: su reflejo caería encima de sí mismo (`Nucleo._aligerar_reflejo`,
	# que ya ha pasado y no ve lo que se monta después).
	mi.layers = Nucleo.CAPA_SIN_REFLEJO
	_mundo.add_child(mi)

## Un triángulo con su color por vértice, mirando hacia `n` (si sale del revés,
## se da la vuelta: la cara vista de Godot es la horaria).
func _tri(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, n: Vector3,
		c0: Color, c1: Color, c2: Color) -> void:
	if (p1 - p0).cross(p2 - p0).dot(n) > 0.0:
		var tp := p1
		p1 = p2
		p2 = tp
		var tc := c1
		c1 = c2
		c2 = tc
	for par: Array in [[p0, c0], [p1, c1], [p2, c2]]:
		st.set_color(par[1])
		st.set_normal(n)
		var p: Vector3 = par[0]
		st.set_uv(Vector2(p.x, p.z))
		st.add_vertex(p)

## Un cuadrilátero p0-p1-p2-p3 con dos normales (la del lado 0 y la del 1) y dos
## colores (el de abajo, p0-p1, y el de arriba, p2-p3).
func _cuadro(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3,
		n0: Vector3, n1: Vector3, c_abajo: Color, c_arriba: Color) -> void:
	var n := (n0 + n1).normalized()
	_tri(st, p0, p1, p2, n, c_abajo, c_abajo, c_arriba)
	_tri(st, p0, p2, p3, n, c_abajo, c_arriba, c_arriba)

# ------------------------------------------------- el relleno de las palas

func _montar_foco() -> void:
	_foco = SpotLight3D.new()
	_foco.name = "FocoAbside"
	_foco.light_color = Nucleo.COLOR_FUEGO.lerp(Color(1.0, 0.88, 0.74), 0.30)
	_foco.light_energy = FOCO_ENERGIA
	_foco.light_specular = 0.3
	_foco.spot_range = FOCO_ALCANCE
	_foco.spot_angle = FOCO_ANGULO
	_foco.spot_angle_attenuation = 1.8
	_foco.shadow_enabled = false
	_mundo.add_child(_foco)
	_foco.look_at_from_position(FOCO_DESDE, FOCO_HACIA, Vector3.UP)
