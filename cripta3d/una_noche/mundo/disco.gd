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
## LO QUE SE LE PREGUNTA: `punto_jiron()` y `punto_jiron_otro()` (el del disco de
## la otra planta), `visibles()` (cuántos discos se ven),
## `estado()` (lo que enseña ahora) y `contar()`.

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
	return {"mallas": n, "triangulos": n * 2, "llamadas": n}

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
