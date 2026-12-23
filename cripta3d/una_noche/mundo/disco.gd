extends RefCounted

## UNA NOCHE · MÓDULO «disco» · LA CAMPANA DEL SUELO.
##
## La campana mayor, vista desde abajo, pintada con luz en el suelo delante de las
## palas: UNA en la nave y OTRA en el ábside, las dos con el mismo estado. No es
## un objeto: la bola pasa por encima y nada nuevo choca. Es el resplandor dorado
## que había bajo la campana grande, mudado a donde se mira (con `[sala] disco =
## true` aquel ya no se enciende: lo apaga `una_noche/mundo/atrezzo.gd`).
##
## LA VERDAD es la noche (`mundo.noche`, las reglas): carga, armada y sonando. Sin
## noche, o con `[sala] disco = false`, no se ve nada.
##
##   vacía     el dibujo en bronce apagado: tres aros y el badajo
##   cargando  el oro avanza por los aros con la carga, sin saltos (`AVANCE`), con
##             un destello en cada entrada a un raíl
##   llena     los tres aros de oro
##   armada    arde: el relleno se vuelve ascua con llamas que suben, los aros se
##             encienden, late a `LATIDO_HZ` y echa lenguas por el borde; más
##             clara que llena, pero sin quemarse en blanco (`BRILLO_ARMADA`…)
##   al sonar  una onda propia se lleva el oro (`ONDA_S`) y queda un rescoldo que
##             se apaga mientras suena. El jirón del candelero sale del disco de
##             la planta donde está la bola (`punto_jiron()`).
##
## Un plano por planta con UN material (el mismo estado), aditivo y sin luz:
## dos llamadas de dibujo, ninguna luz de Godot. Va en `CAPA_SIN_REFLEJO` (se
## cuelga después de montar el mundo y no pasa por `_aligerar_reflejo`). No se
## oscurece con la sala: su luz se multiplica por lo que la sala baja la
## exposición, como el candelero (hasta `TOPE_LUZ`).
##
## CADA BOLA HACE SOMBRA en su luz (`SOMBRA_*`): un círculo blando alrededor de
## cada bola apaga el disco, para que la bola se lea encima, también armado.
##
## EL DERRAME (`derrame(perdido)`, con `[sala] derrame_visible = true`; lo mira
## `mundo_noche.gd`): al perder la bola, chispas de oro que saltan de cada disco,
## ruedan por el suelo y se van por el hueco entre las palas de su piso; más, y más
## gordas, cuanto más se pierda. El dibujo del disco no baja: enseña lo llena que está
## la campana, no lo juntado, y eso no cambia al perder la bola. Las chispas no se crean
## hasta la primera vez que hacen falta. En la pausa se quedan quietas.
##
## LO QUE SE LE PREGUNTA: `punto_jiron()` y `punto_jiron_otro()` (el del disco de
## la otra planta), `visibles()` (cuántos discos se ven),
## `estado()` (lo que enseña ahora), `contar()`, `chispas_vistas()` y
## `chispas_creadas()` (las del derrame).

const Nucleo := preload("res://cripta3d/mundo_cripta.gd")
const SOMBREADOR: Shader = preload("res://cripta3d/una_noche/mundo/disco.gdshader")
const RUIDO: Texture2D = preload("res://cripta3d/texturas/ruido_manchas.png")

## ---- LOS NÚMEROS DE TACTO (se preguntarán) ----
## DÓNDE Y CUÁNTO MIDE, en px de mesa. La nave: entre los dos tirachinas, delante
## de las palas; con 66 px de radio no toca los tirachinas ni las paredes de los
## carriles y pasa por debajo de las puntas de las palas levantadas (y = 1182);
## acaba justo debajo de la rosa del suelo (y ≈ 1060).
const CENTRO_NAVE := Vector2(200.0, 1128.0)
const RADIO_NAVE := 66.0
## El ábside: delante de sus palas (ejes en y = 500), entre las guías. Más chico:
## arriba el hueco es más estrecho y la boca del altar y el final de la escalinata
## están cerca. Era (200, 440) con radio 46: pisaba la boca del raíl del ALTAR
## (250, 424) y su flecha tenía que ir apartada 34 px a un lado, en paralelo al
## raíl (parecía señalar el estrado). Bajado, llevado a la izquierda y algo más
## chico, la flecha vuelve a ir en línea con su boca y solo un 6 % de su placa
## cae dentro del disco (16 % con las lenguas, armada).
const CENTRO_ABSIDE := Vector2(188.0, 456.0)
const RADIO_ABSIDE := 38.0
## Sobre el suelo (las incrustaciones van a ras; con menos se pelean).
const ALTO_SUELO := 0.015
## Dónde nace el jirón: un poco por encima del centro del disco.
const ALTO_JIRON := 0.05

## LOS TIEMPOS. Lo que tarda el oro en recorrer la carga entera (1/s: con 1,2,
## una entrada de 0,48 se pinta en 0,4 s); el destello de una entrada; lo que
## tarda en entrar y salir «armada»; el latido (por segundo); la onda al sonar.
const AVANCE := 1.2
const DESTELLO_S := 0.45
const ARMA_S := 0.35
const LATIDO_HZ := 1.2
const ONDA_S := 0.9
## Sin `sonando` en la noche (un toque forzado a mano), lo que dura el rescoldo.
const RESCOLDO_S := 4.0

## LOS BRILLOS (multiplican el color de la paleta; el dibujo vacío, apagado).
const BRILLO_DIBUJO := 0.40
const BRILLO_RELLENO := 0.75
## Las lenguas del borde, armada (era 1,3: con el resto más bajo, el borde salía
## blanco).
const BRILLO_LENGUAS := 1.0
const BRILLO_ONDA := 1.8
const BRILLO_RESCOLDO := 0.9
## ARMADA: ARDE SIN QUEMARSE. Antes (relleno ×1,6 y un latido de ±35 %) en lo
## alto del latido el 93-96 % del disco salía a 245 o más de claridad: una mancha
## blanca sin aros, y su brillo (el «glow» de la sala) lavaba la bola de encima.
## Ahora la luz sube poco y lo que cambia es el color y el movimiento:
##   BRILLO_ARMADA  por cuánto se multiplica el relleno (era 1,6);
##   LATE_ARMADA    lo que sube y baja con el latido, ± sobre 1 (era 0,35);
##   ASCUA_ARMADA   cuánto se vuelve ascua el relleno (0 oro, 1 ascua; era 0);
##   AROS_ARMADA    lo que se encienden los aros y el badajo (era 1);
##   RESPIRA_ARMADA la luz de todo el disco que respira (era 0,30);
##   LLAMAS_ARMADA  lo que marcan las llamas que suben por dentro (era 0).
## Medido con estos (vista de jugar, en lo alto del latido): nave 220 de media y
## 15 % a 245 o más, ábside 213 y 13 %; con la vela baja, 217 / 14 % y 209 / 13 %.
## A medias, 154 y 147. Se ven los aros (desviación 23-33; quemado era 5-14).
const BRILLO_ARMADA := 0.95
const LATE_ARMADA := 0.15
const ASCUA_ARMADA := 0.75
const AROS_ARMADA := 1.6
const RESPIRA_ARMADA := 0.05
const LLAMAS_ARMADA := 0.5
## El dibujo vacío del ábside: su suelo es más claro que el de la nave y con el
## mismo brillo el disco vacío lucía igual que el suelo de alrededor (×0,96; en
## la nave ×1,5). Por cuánto se multiplica allí (1 = como en la nave). Con 1,5
## queda en ×1,09 (con la vela baja, ×1,18): se lee algo más sin que parezca otra
## pieza; más ya hacía del dibujo vacío una diana encendida.
const REALCE_ABSIDE := 1.5
## LA SOMBRA DE LAS BOLAS en la luz del disco, en radios de bola: dentro de
## `SOMBRA_DENTRO` apaga entera, a `SOMBRA_FUERA` ya nada; `SOMBRA_FUERZA` es
## cuánto apaga como mucho (0 la quita). Se va apagando cuando la bola sube
## (un raíl, un salto): nada ya a `SOMBRA_ALTO` unidades sobre el suelo.
## Hasta cuatro bolas (la multibola). Medido con la bola parada dentro del disco,
## contra la misma bola en el cuadro siguiente con el disco escondido (cociente
## bola / suelo de 1,5 a 2,3 radios alrededor): con 2,35 / 3,65 / 1 se distingue
## igual que sin disco (de −4 % a +0 % de media; lo peor, −9 %). Más chica se
## pierde: con 1,9 / 3,3, hasta −19 % de media armada; con 1,2 / 2,45 / 0,9, hasta
## −69 % (el suelo de alrededor queda tan claro como la bola). Es grande: en
## captura se lee como la sombra de la bola comiéndose la luz, blanda. Se pregunta.
const SOMBRA_DENTRO := 2.35
const SOMBRA_FUERA := 3.65
const SOMBRA_FUERZA := 1.0
const SOMBRA_ALTO := 0.3
## Lo más que se compensa la sala a oscuras. Con la vela a 8 s la sala baja a
## 0,64 y compensarlo entero (×1,56) dejaba el disco armado en una mancha blanca
## sin dibujo (visto en captura); con 1,25 sigue siendo lo que más luce del suelo.
const TOPE_LUZ := 1.25

## LAS CHISPAS DEL DERRAME. De `CHISPAS_MIN` (se pierde muy poco) a `CHISPAS_MUCHO`
## (se pierde `DERRAME_MUCHO` o más; en las cuatro noches jugadas, lo más fueron unos
## 5.000 y lo normal entre 300 y 3.500). `CHISPAS_TOPE`: las que caben en el aire si se
## pierden dos bolas seguidas.
const CHISPAS_MIN := 5
const CHISPAS_MUCHO := 64
const DERRAME_MUCHO := 4500.0
const CHISPAS_TOPE := 128
## Lo que tardan en salir todas (s), y lo que dura cada una de la que sale a la que se va.
const CHISPA_SALE_S := 0.40
const CHISPA_VIVE_S := Vector2(0.95, 1.45)
## El tamaño (ancho y largo, en unidades: 0,01 es un px de mesa) con poco y con mucho.
const CHISPA_TAM_POCO := Vector2(0.022, 0.050)
const CHISPA_TAM_MUCHO := Vector2(0.034, 0.085)
const CHISPA_ENERGIA := 2.6
## Por dónde se van (px de mesa): el hueco entre las palas y el fondo, en cada piso.
const HUECO_NAVE := Vector2(200.0, 1222.0)
const FONDO_NAVE := Vector2(200.0, 1300.0)
const HUECO_ABSIDE := Vector2(200.0, 528.0)
const FONDO_ABSIDE := Vector2(200.0, 562.0)
## Media anchura del chorro al pasar por el hueco (px de mesa), en cada piso.
const ANCHO_NAVE := 13.0
const ANCHO_ABSIDE := 9.0
const SOMBREADOR_CHISPA := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float energia = 2.6;
void fragment() {
	vec2 q = abs(UV - vec2(0.5)) * 2.0;
	float a = (1.0 - q.x * q.x) * (1.0 - q.y * q.y);
	ALBEDO = COLOR.rgb * energia;
	ALPHA = clamp(a * a * COLOR.a, 0.0, 1.0);
}
"""

var _mundo: Nucleo
var _calidad := 0
var _mat: ShaderMaterial
var _nave: MeshInstance3D
var _abside: MeshInstance3D
var _mios: Array[MeshInstance3D] = []
var _encendido := false

## Lo que se ve ahora.
var _carga_vista := 0.0
var _armada_vista := 0.0
var _destello := 0.0
var _vacia := -1.0
var _rescoldo_propio := 0.0
var _rescoldo := 0.0
## Lo que dijo la noche el cuadro anterior (para ver lo que cambia).
var _carga_antes := 0.0
var _sonando_antes := 0.0
## Cuándo empezó la última onda (s de `mundo.tiempo`), para no darla dos veces.
var _onda_en := -100.0
## Las chispas del derrame: {t, vive, sale (de −1 a 1 y de −1 a 1, en radios), va, tam}.
## Las dos plantas enseñan las mismas. `_mm_chispas`: el dibujo de cada planta, vacío
## hasta el primer derrame.
var _chispas: Array[Dictionary] = []
var _mm_chispas: Array[MultiMeshInstance3D] = []
var _mat_chispa: ShaderMaterial = null
var _azar := RandomNumberGenerator.new()

func montar(mundo: Node3D) -> void:
	_mundo = mundo as Nucleo
	_mat = ShaderMaterial.new()
	_mat.shader = SOMBREADOR
	_mat.set_shader_parameter("tex_ruido", RUIDO)
	_mat.set_shader_parameter("bronce", Paleta.ORO_OSCURO)
	_mat.set_shader_parameter("oro", Paleta.ORO)
	_mat.set_shader_parameter("oro_claro", Paleta.ORO_CLARO)
	_mat.set_shader_parameter("ascua", Paleta.NARANJA)
	_mat.set_shader_parameter("brillo_dibujo", BRILLO_DIBUJO)
	_mat.set_shader_parameter("brillo_relleno", BRILLO_RELLENO)
	_mat.set_shader_parameter("brillo_armada", BRILLO_ARMADA)
	_mat.set_shader_parameter("brillo_lenguas", BRILLO_LENGUAS)
	_mat.set_shader_parameter("brillo_onda", BRILLO_ONDA)
	_mat.set_shader_parameter("brillo_rescoldo", BRILLO_RESCOLDO)
	_mat.set_shader_parameter("late_armada", LATE_ARMADA)
	_mat.set_shader_parameter("ascua_armada", ASCUA_ARMADA)
	_mat.set_shader_parameter("aros_armada", AROS_ARMADA)
	_mat.set_shader_parameter("respira_armada", RESPIRA_ARMADA)
	_mat.set_shader_parameter("llamas_armada", LLAMAS_ARMADA)
	_mat.set_shader_parameter("realce_abside", REALCE_ABSIDE)
	# El plano con el centro a menos de esta z del mundo es el del ábside.
	_mat.set_shader_parameter("corte_z", (CENTRO_NAVE.y + CENTRO_ABSIDE.y) * 0.5 * Nucleo.E)
	var rb := float(_mundo.r_bola)
	_mat.set_shader_parameter("sombra_dentro", SOMBRA_DENTRO * rb)
	_mat.set_shader_parameter("sombra_fuera", SOMBRA_FUERA * rb)
	_mat.set_shader_parameter("sombra_fuerza", SOMBRA_FUERZA)
	_nave = _plano("DiscoNave", CENTRO_NAVE, RADIO_NAVE)
	_abside = _plano("DiscoAbside", CENTRO_ABSIDE, RADIO_ABSIDE)
	actualizar(0.0)

func _plano(nombre: String, centro: Vector2, radio: float) -> MeshInstance3D:
	var plano := PlaneMesh.new()
	# El borde del disco va a 1/1,25 del plano: el resto es para las lenguas.
	plano.size = Vector2.ONE * radio * 2.0 * 1.25 * Nucleo.E
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = plano
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = Nucleo.CAPA_SIN_REFLEJO
	mi.position = Vector3(centro.x * Nucleo.E, _mundo.altura_en(centro) + ALTO_SUELO, centro.y * Nucleo.E)
	mi.visible = false
	_mundo.add_child(mi)
	_mios.append(mi)
	return mi

func calidad(n: int) -> void:
	_calidad = clampi(n, 0, 2)

# ------------------------------------------------------------------ sucesos

## Suena la campana: la onda se lleva el oro. Lo llama `mundo_noche.toque()`, y
## también se da solo cuando la noche empieza a sonar (lo que llegue primero).
func toque() -> void:
	if _mundo == null or _mundo.tiempo - _onda_en < ONDA_S * 0.5:
		return
	_onda_en = _mundo.tiempo
	_vacia = 0.0
	_carga_vista = 0.0
	_armada_vista = 0.0
	_rescoldo_propio = 1.0

## Todo como al empezar (otra noche).
func reiniciar() -> void:
	_carga_vista = _carga_de_la_noche()
	_carga_antes = _carga_vista
	_armada_vista = 0.0
	_destello = 0.0
	_vacia = -1.0
	_rescoldo_propio = 0.0
	_rescoldo = 0.0
	_sonando_antes = 0.0
	_quitar_chispas()

## Se pierde repique (`perdido`, más de cero): sus chispas. Sin disco a la vista no
## hay de dónde salgan.
func derrame(perdido: float) -> void:
	if not _encendido or perdido <= 0.0:
		return
	_crear_chispas()
	var f := _fuerza_derrame(perdido)
	for _k in cuantas_chispas(perdido):
		if _chispas.size() >= CHISPAS_TOPE:
			_chispas.pop_front()
		# De cualquier sitio del disco (repartidas por su superficie).
		var ang := _azar.randf_range(0.0, TAU)
		var de := Vector2.from_angle(ang) * sqrt(_azar.randf_range(0.02, 0.92))
		_chispas.append({"t": -_azar.randf_range(0.0, CHISPA_SALE_S),
			"vive": _azar.randf_range(CHISPA_VIVE_S.x, CHISPA_VIVE_S.y),
			"sale": de, "va": _azar.randf_range(-1.0, 1.0), "bota": _azar.randf_range(0.05, 0.16),
			"tam": CHISPA_TAM_POCO.lerp(CHISPA_TAM_MUCHO, f) * _azar.randf_range(0.8, 1.2)})
	_poner_chispas(0.0)

## Cuánto es lo perdido, de 0 a 1 (sube deprisa al principio: entre perder 300 y
## perder 1.500 se tiene que notar).
static func _fuerza_derrame(perdido: float) -> float:
	return pow(clampf(perdido / DERRAME_MUCHO, 0.0, 1.0), 0.7)

## Cuántas chispas echa cada disco al perder `perdido` de repique.
static func cuantas_chispas(perdido: float) -> int:
	if perdido <= 0.0:
		return 0
	return int(round(lerpf(CHISPAS_MIN, CHISPAS_MUCHO, _fuerza_derrame(perdido))))

# ----------------------------------------------------------------- preguntas

## El punto del mundo de donde sale el jirón del toque: el centro del disco de la
## planta donde está la bola (sin bola o sin plantas, la nave).
func punto_jiron() -> Vector3:
	var centro := CENTRO_NAVE
	if _planta_de_la_bola() == "abside":
		centro = CENTRO_ABSIDE
	return Vector3(centro.x * Nucleo.E, _mundo.altura_en(centro) + ALTO_JIRON, centro.y * Nucleo.E)

## El del OTRO disco (el de la planta donde no está la bola): de ahí sale el
## jirón cuando el de la bola no está en pantalla y este sí (la bola abajo y la
## vista del ÁBSIDE; la bola arriba y las vistas CENITAL o PLAZA).
func punto_jiron_otro() -> Vector3:
	var centro := CENTRO_ABSIDE
	if _planta_de_la_bola() == "abside":
		centro = CENTRO_NAVE
	return Vector3(centro.x * Nucleo.E, _mundo.altura_en(centro) + ALTO_JIRON, centro.y * Nucleo.E)

## «nave» o «abside».
func _planta_de_la_bola() -> String:
	if _mundo == null or _mundo.mesa == null or not _mundo.mesa.has_method("zona_de"):
		return "nave"
	var b: Variant = _mundo.mesa.bola_en_peligro()
	if b == null:
		return "nave"
	return "abside" if String(_mundo.mesa.call("zona_de", (b as Object).get("pos"))) == "abside" else "nave"

## Cuántos discos se ven (0 o 2).
func visibles() -> int:
	var n := 0
	for mi in _mios:
		if is_instance_valid(mi) and mi.visible:
			n += 1
	return n

## Lo que enseña ahora, para las comprobaciones.
func estado() -> Dictionary:
	return {"carga": _carga_vista, "armada": _armada_vista, "destello": _destello,
		"vacia": _vacia, "rescoldo": _rescoldo, "visibles": visibles(),
		"nave": _nave.position if _nave != null else Vector3.ZERO,
		"abside": _abside.position if _abside != null else Vector3.ZERO}

func contar() -> Dictionary:
	var n := visibles()
	var c := 0
	for mmi in _mm_chispas:
		if mmi.visible:
			c += 1
	return {"mallas": n + c, "triangulos": n * 2 + c * chispas_vistas() * 2, "llamadas": n + c}

## Cuántas chispas del derrame hay en el aire en cada disco.
func chispas_vistas() -> int:
	return _mm_chispas[0].multimesh.visible_instance_count \
		if not _mm_chispas.is_empty() and _mm_chispas[0].visible else 0

## Los dibujos de las chispas que hay creados: 0 hasta el primer derrame, luego 2.
func chispas_creadas() -> int:
	return _mm_chispas.size()

## Dónde están ahora las chispas de una planta (0 la nave, 1 el ábside), en el mundo.
func sitios_chispas(planta: int) -> PackedVector3Array:
	var a := PackedVector3Array()
	for c: Dictionary in _chispas:
		if float(c["t"]) >= 0.0:
			a.append(_sitio_chispa(c, planta, float(c["t"]) / float(c["vive"])))
	return a

# ------------------------------------------------------------------ cada cuadro

func _noche() -> Object:
	return _mundo.get("noche") as Object if _mundo != null else null

func _carga_de_la_noche() -> float:
	var n := _noche()
	return clampf(float(n.get("carga")), 0.0, 1.0) if n != null else 0.0

func _interruptor() -> bool:
	if not _mundo.has_method("interruptor"):
		return true
	return bool(_mundo.call("interruptor", "sala", "disco", true))

func actualizar(delta: float) -> void:
	if _mundo == null:
		return
	var n := _noche()
	var si := n != null and _interruptor()
	if si != _encendido:
		_encendido = si
		for mi in _mios:
			mi.visible = si
		if si:
			reiniciar()
		else:
			_quitar_chispas()
	if not si:
		return
	var carga := _carga_de_la_noche()
	var armada := bool(n.get("armada"))
	# Con la noche terminada, `sonando` se queda congelado (la noche ya no avanza):
	# el disco no lo lee y usa su rescoldo propio, que se apaga solo.
	var sonando := 0.0 if n.get("terminada") == true else maxf(float(n.get("sonando")), 0.0)
	var sonando_t := maxf(float(n.get("sonando_tiempo")), 0.1)
	# Una entrada a un raíl sube la carga: destello.
	if carga > _carga_antes + 0.001:
		_destello = 1.0
	_carga_antes = carga
	# Empieza a sonar: la onda (si no la ha dado ya `toque()`).
	if sonando > _sonando_antes + 0.01:
		toque()
	_sonando_antes = sonando

	_destello = maxf(_destello - delta / DESTELLO_S, 0.0)
	if _vacia >= 0.0:
		_vacia += delta / ONDA_S
		if _vacia >= 1.0:
			_vacia = -1.0
		_carga_vista = 0.0
		_armada_vista = 0.0
	else:
		_carga_vista = move_toward(_carga_vista, carga, delta * AVANCE)
		_armada_vista = move_toward(_armada_vista, 1.0 if armada else 0.0, delta / ARMA_S)
	_rescoldo_propio = maxf(_rescoldo_propio - delta / RESCOLDO_S, 0.0)
	var suena := sonando / sonando_t if sonando > 0.0 else _rescoldo_propio
	# El rescoldo asoma cuando la onda ya ha pasado del centro.
	var asoma := 1.0 if _vacia < 0.0 else smoothstep(0.15, 0.5, _vacia)
	_rescoldo = clampf(suena, 0.0, 1.0) * asoma

	var t := _mundo.tiempo
	_mat.set_shader_parameter("carga", _carga_vista)
	_mat.set_shader_parameter("armada", _armada_vista)
	_mat.set_shader_parameter("latido", 0.5 + 0.5 * sin(TAU * LATIDO_HZ * t))
	_mat.set_shader_parameter("destello", _destello)
	_mat.set_shader_parameter("vacia", _vacia)
	_mat.set_shader_parameter("rescoldo", _rescoldo)
	_mat.set_shader_parameter("reloj", t)
	var luz := 1.0
	if _mundo.has_method("luz_compensada"):
		luz = float(_mundo.call("luz_compensada"))
	_mat.set_shader_parameter("luz", minf(luz, TOPE_LUZ))
	_pasar_bolas()
	if not _chispas.is_empty():
		_mat_chispa.set_shader_parameter("energia", CHISPA_ENERGIA * minf(luz, TOPE_LUZ))
		var quieto: bool = _mundo.has_method("en_pausa") and bool(_mundo.call("en_pausa"))
		_poner_chispas(0.0 if quieto else delta)

# -------------------------------------------------------- las chispas del derrame

func _crear_chispas() -> void:
	if not _mm_chispas.is_empty():
		return
	_azar.randomize()
	var sh := Shader.new()
	sh.code = SOMBREADOR_CHISPA
	_mat_chispa = ShaderMaterial.new()
	_mat_chispa.shader = sh
	_mat_chispa.set_shader_parameter("energia", CHISPA_ENERGIA)
	for nombre: String in ["DerrameNave", "DerrameAbside"]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		var q := QuadMesh.new()
		q.size = Vector2.ONE
		mm.mesh = q
		mm.instance_count = CHISPAS_TOPE
		mm.visible_instance_count = 0
		var mmi := MultiMeshInstance3D.new()
		mmi.name = nombre
		mmi.multimesh = mm
		mmi.material_override = _mat_chispa
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.layers = Nucleo.CAPA_SIN_REFLEJO
		# La mesa entera: las chispas se mueven y la caja no se vuelve a calcular.
		mmi.custom_aabb = AABB(Vector3(0.0, -0.5, 0.0), Vector3(4.0, 2.0, 13.5))
		mmi.visible = false
		_mundo.add_child(mmi)
		_mm_chispas.append(mmi)

func _quitar_chispas() -> void:
	_chispas.clear()
	for mmi in _mm_chispas:
		mmi.visible = false
		mmi.multimesh.visible_instance_count = 0

## Avanza las chispas y las dibuja en las dos plantas.
func _poner_chispas(delta: float) -> void:
	var quedan: Array[Dictionary] = []
	for c: Dictionary in _chispas:
		c["t"] = float(c["t"]) + delta
		if float(c["t"]) < float(c["vive"]):
			quedan.append(c)
	_chispas = quedan
	var cam: Camera3D = _mundo.get_viewport().get_camera_3d() if _mundo.is_inside_tree() else null
	for planta in _mm_chispas.size():
		var mm := _mm_chispas[planta].multimesh
		var n := 0
		for c: Dictionary in _chispas:
			if float(c["t"]) < 0.0:
				continue
			var u := float(c["t"]) / float(c["vive"])
			var p := _sitio_chispa(c, planta, u)
			var v := _sitio_chispa(c, planta, minf(u + 0.02, 1.02)) - p
			var y := v.normalized() if v.length() > 1.0e-5 else Vector3.BACK
			# De cara a la cámara, estirada hacia donde va.
			var z := (cam.global_position - p).normalized() if cam != null else Vector3.UP
			var x := y.cross(z)
			x = x.normalized() if x.length() > 1.0e-3 else Vector3.RIGHT
			z = x.cross(y).normalized()
			var tam: Vector2 = c["tam"]
			if planta == 1:
				tam *= 0.8
			mm.set_instance_transform(n, Transform3D(Basis(x * tam.x, y * tam.y * lerpf(0.7, 1.6, u), z), p))
			# De oro claro a ascua, y se apaga al llegar al fondo.
			var color := Paleta.ORO_CLARO.lerp(Paleta.NARANJA, u * u).srgb_to_linear()
			color.a = smoothstep(0.0, 0.06, u) * (1.0 - smoothstep(0.78, 1.0, u))
			mm.set_instance_color(n, color)
			n += 1
		mm.visible_instance_count = n
		_mm_chispas[planta].visible = n > 0

## Por dónde va una chispa cuando lleva `u` (0 a 1) de su vida: salta del disco, y
## acelera hacia el hueco entre las palas y el fondo, como lo que rueda cuesta abajo.
func _sitio_chispa(c: Dictionary, planta: int, u: float) -> Vector3:
	var centro := CENTRO_NAVE if planta == 0 else CENTRO_ABSIDE
	var radio := RADIO_NAVE if planta == 0 else RADIO_ABSIDE
	var hueco := HUECO_NAVE if planta == 0 else HUECO_ABSIDE
	var fondo := FONDO_NAVE if planta == 0 else FONDO_ABSIDE
	var ancho := ANCHO_NAVE if planta == 0 else ANCHO_ABSIDE
	var va := float(c["va"])
	var p0: Vector2 = centro + (c["sale"] as Vector2) * radio
	var p1 := hueco + Vector2(va * ancho, 0.0)
	var p2 := fondo + Vector2(va * ancho * 0.7, 0.0)
	var s := pow(maxf(u, 0.0), 1.7)
	var p := p0.lerp(p1, s).lerp(p1.lerp(p2, s), s)
	# El salto de salida, y un segundo bote más bajo.
	var alto := 0.0
	if u < 0.35:
		alto = float(c["bota"]) * 4.0 * (u / 0.35) * (1.0 - u / 0.35)
	elif u < 0.60:
		alto = float(c["bota"]) * 1.4 * ((u - 0.35) / 0.25) * (1.0 - (u - 0.35) / 0.25)
	return Vector3(p.x * Nucleo.E, _mundo.altura_en(p0) + ALTO_SUELO + 0.02 + alto, p.y * Nucleo.E)

## Dónde están las bolas (hasta cuatro) para su sombra en la luz del disco: x y z
## del mundo y la fuerza, que se apaga al subir del suelo (como la sombra de
## contacto de `mundo/bola.gd`). Las que no hay, fuerza 0.
func _pasar_bolas() -> void:
	var k := 0
	# La cámara: la sombra se centra donde la bola tapa el suelo visto desde ella
	# y se aplasta hacia ella, para que en la pantalla sea un halo redondo.
	var cam: Camera3D = _mundo.get_viewport().get_camera_3d() if _mundo.is_inside_tree() else null
	if cam != null:
		var fwd := -cam.global_transform.basis.z
		var eje := Vector2(fwd.x, fwd.z)
		if eje.length() > 0.01:
			_mat.set_shader_parameter("sombra_eje", eje.normalized())
		_mat.set_shader_parameter("sombra_aplasta", clampf(-fwd.y, 0.2, 1.0))
	if _mundo.mesa != null:
		for b: Variant in _mundo.mesa.get("bolas"):
			if k >= 4:
				break
			var bo := b as Object
			if bo == null or not bool(bo.get("viva")) or int(bo.get("platillo")) >= 0:
				continue
			var p: Vector3 = _mundo.posicion_bola(b)
			var suelo := _mundo.altura_en(bo.get("pos"))
			var alto := p.y - float(_mundo.r_bola) - suelo
			var f := 1.0 - clampf(alto / SOMBRA_ALTO, 0.0, 1.0)
			# Donde el rayo de la cámara por el centro de la bola da en el suelo.
			var en := p
			if cam != null and cam.global_position.y > p.y + 0.01:
				var o := cam.global_position
				en = o + (p - o) * ((o.y - suelo) / (o.y - p.y))
			_mat.set_shader_parameter("bola%d" % k, Vector3(en.x, en.z, f))
			k += 1
	while k < 4:
		_mat.set_shader_parameter("bola%d" % k, Vector3.ZERO)
		k += 1
