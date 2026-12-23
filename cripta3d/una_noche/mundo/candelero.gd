extends RefCounted

## UNA NOCHE · MÓDULO «candelero» · LA VELA, COLGADA DE LA CÁMARA.
##
## UN SOLO candelero de hierro, siempre en el mismo sitio de la pantalla (abajo a
## la izquierda), derecho y del mismo tamaño, mire donde mire la cámara. Antes
## había dos, uno por planta, de pie en la sala: el cirio medía 79 px de mediana,
## salía tumbado 31–46°, se movía con la cámara y cambiaba de sitio 51 veces por
## noche (informe de la revisión, «vela»). Los dos de la sala ya no están.
##
## CÓMO SE CUELGA. Lo suyo cuelga de la cámara de juego (la `Camera3D` del mundo
## que se ve, `get_viewport().get_camera_3d()`; no la del reflejo): se monta en el
## mundo, como cualquier módulo, y en el primer cuadro con cámara se muda a ella
## (`anclar`). Su sitio (`_xf`, en el espacio de la cámara) sale cada cuadro de un
## punto de la pantalla, `ANCLA_PX` en px de una pantalla de 1080 de alto, pegado
## al borde de abajo y al de la izquierda y escalado con el alto de la ventana, a
## `PROFUNDIDAD` delante del ojo y con `K_PX` px por unidad: da igual el campo de
## visión (la tecla C) y el tamaño de la ventana. Se recoloca también justo antes
## de dibujar (`RenderingServer.frame_pre_draw`), porque la escena pone la cámara
## DESPUÉS de `mundo.actualizar()`: así no va un cuadro tarde ni al cambiar de
## vista. Lo de dentro (cirio, velitas, gotas, llamas, ánimas, humo y chispas) va
## en el marco del propio candelero.
##
## MEDIDO EN CAPTURA a 1920×1080 con la escena de verdad (nave, ábside, saque,
## las vistas de la C, portada, pausa y fin; el mismo sitio y el mismo tamaño en
## todas): el cirio a tope, 293 px (290–298 en las vistas de la C; al mínimo, 45),
## derecho (0°); las ánimas encendidas, 23–30 px de ancho con 34–45 px de hueco, y
## las copas acaban en y ≤ 921, por encima de la franja borrosa de abajo (929); la
## esquila, 74–79 px; las velitas, 56–58 px y la del alba, 70; la caja entera,
## x 54–429 · y 412–975 (en las vistas de la C, x 48–431 · y 404–976), por encima
## del bloque «CAMPANA MAYOR» del marcador (y = 996). En 120 s de noche jugada la
## bola no entró nunca en la caja (x mínima de la bola, 469 px).
##
## DE ABAJO ARRIBA:
##   · EL PIE redondo y el ASTIL, con un nudo.
##   · EL TRAVESAÑO BAJO con SEIS COPAS de bronce: en cada una arde un ÁNIMA, una
##     llama fría blanco verdosa, que se encienden de izquierda a derecha. La
##     apagada se queda en una brasa chica dentro de su copa: se cuentan las seis.
##   · LA REPISA de la izquierda con LAS VELITAS DE HORA, una por hora
##     (`horas_alba − 1`), grises hasta que se cumple la suya, y a la derecha,
##     más alta y rosada, LA DEL ALBA, que aparece apagada al cumplir la penúltima
##     y prende al amanecer.
##   · EL PLATO y EL CIRIO, marfil, del 15 al 100 % de su alto según vela/tope, y
##     su LLAMA. Vela baja: la llama tiembla.
##   · LA HORCA de la derecha con LA ESQUILA: se inclina con la carga (0 a 25°) y
##     se enciende con ella (llena, dorada); ARMADA tiembla (±3°, 8 Hz) y se pone
##     clara y brillante, y suelta una chispa cada `CHISPA_ARMADA_CADA`; al tocar
##     voltea 360° en 0,6 s. Desde el 11-dic solo con `[sala] campanilla = true`
##     (`campanilla`); de serie no está: la campana se lee en el suelo (el disco).
##
## LA LUZ. Nada de esto se oscurece con la sala (`mundo_noche.gd` baja la
## exposición): la llama, las ánimas, la cera y el humo se multiplican por
## `compensa` (1/exposición) y el hierro y el bronce por `compensa`^0,7, para que
## sigan siendo hierro. Y `brillo` (lo pone la sala: 1 de noche, menos con la
## noche terminada) lo apaga todo un poco cuando la vela ya no arde.
##
## LOS EFECTOS, en el propio candelero: la gota de cera cae del cirio al pie; el
## derrame suelta chispas de la esquila (llamitas del mismo MultiMesh de las
## llamas: sin malla nueva); el humo sube del pabilo; la velita de hora prende con
## un fogonazo. EL JIRÓN DEL TOQUE sale del disco del suelo de la planta donde
## está la bola (`disco`, `origen_jiron`), o si ese no está en pantalla, del de la
## otra planta (`origen_jiron_otro`), o, sin disco, de la campana grande de
## la sala si se ve, hasta el punto del mundo que cae detrás de la llama del cirio
## en la pantalla (`JIRON_HONDO` por el rayo de la cámara): a 0,3 del ojo no se
## veía. Nace por debajo de la franja de arriba de la pantalla (las pistas de
## texto salen ahí) y se dibuja encima de todo. Si no hay de dónde (en el ábside
## la campana se esconde), va de la esquila a la llama, y sin esquila no hay.
##
## EL PRESUPUESTO: ninguna luz; nada hace sombra; todo en `CAPA_SIN_REFLEJO` (el
## reflejo del suelo no lo ve); lo sólido sin sombreado; seis llamadas de dibujo
## (hierro, cera, esquila, llamas, ánimas y humo) y una más, el jirón, cuando lo
## hay. `contar()` lo dice: medido, 6 llamadas y 3556 triángulos, y el motor
## cuenta 446 llamadas con él y 440 sin él (la misma diferencia, 6 / 3556).
##
## LO QUE LE DICE `mundo_noche.gd` (cada cuadro, antes de `actualizar`):
##   alto        0..1 vela/tope (el cirio va del 15 al 100 % de su alto)
##   carga       0..1 la carga de la campana
##   armada, encendida, terminada, alba, baja    lo que dicen
##   animas      0..1 ánimas/ánimas_por_hora
##   horas, horas_alba
##   compensa    1/exposición de la sala
##   brillo      0..1 cuánto luce todo (la sala lo baja con la noche terminada)
## Y LOS SUCESOS: `toque(segundos)`, `gota()`, `derrame()`, `encender()`,
## `apagar()`, `hora(n)`, `reiniciar()`; y `ver(si)`, que lo esconde entero.
## Y LO QUE SE LE PREGUNTA: `llama_en_pantalla()`, `candelero_en_pantalla()`,
## `contar()` (escondido, cuenta cero).

const Nucleo := preload("res://cripta3d/mundo_cripta.gd")
const LLAMA_ORIGEN: Shader = preload("res://cripta3d/mundo/atrezzo_llama.gdshader")
const JIRON_ORIGEN: Shader = preload("res://cripta3d/mundo/efectos_jiron.gdshader")
const RUIDO: Texture2D = preload("res://cripta3d/texturas/ruido_manchas.png")

## EL ANCLA: dónde cae el pie (px de una pantalla de 1920×1080, contados desde
## el borde de abajo y el de la izquierda), cuántos px mide una unidad del
## candelero en esa pantalla, a qué distancia del ojo va (el plano cercano es
## 0,1; a 2,0 se metía detrás del suelo en la vista CRIATURA), y el giro y el
## cabeceo que se le dan además de ponerlo de cara al ojo (con 10° de giro el
## travesaño salía muy torcido y la caja se pasaba de x = 40 por la izquierda).
const ANCLA_PX := Vector2(256.0, 962.0)
const K_PX := 720.0
const ALTO_REF := 1080.0
const PROFUNDIDAD := 0.3
const GIRO := 0.0
const CABECEO := 10.0
## Lo que se compensa lo sólido de la exposición de la sala (1 = nada de
## oscurecerse; 0 = como la sala).
const PARTE_HIERRO := 0.7
const PARTE_CERA := 1.0

## LAS MEDIDAS, en el marco del candelero (Y arriba, X a la derecha, Z al ojo).
const Y_PIE := 0.03
const R_PIE := 0.075
const R_ASTIL := 0.012
const Y_ANIMAS := 0.065
const X_ANIMAS: Array[float] = [-0.1925, -0.1155, -0.0385, 0.0385, 0.1155, 0.1925]
## Lo que el travesaño pasa de la última copa (luego, la bola de la punta).
const PUNTA_TRAVESANO := 0.012
const R_COPA := 0.025
const ALTO_COPA := 0.030
const Y_PLATO := 0.20
const R_PLATO := 0.063
const R_CIRIO := 0.046
const ALTO_CIRIO := 0.42
## El cirio, de lo más bajo a lo más alto (fracción de `ALTO_CIRIO`).
const CIRIO_MIN := 0.15
## La horca de la esquila, a la derecha.
const X_HORCA := 0.175
const Y_HORCA := 0.64
const ESQUILA_EJE := Vector3(0.125, 0.615, 0.0)
const ESQUILA_ESCALA := 1.75
## La repisa de las velitas, a la izquierda.
const ESTANTE_Y := 0.19
const ESTANTE_X0 := -0.212
const ESTANTE_X1 := -0.07
const R_VELITA := 0.013
const ALTO_VELITA := 0.075
const R_ALBA := 0.016
const ALTO_ALBA := 0.095
## Las velitas de hora que caben, como mucho (más la del alba).
const MAX_HORAS := 5

## LAS LLAMAS: ancho y alto (unidades del candelero) y su fuerza.
const LLAMA_CIRIO := Vector2(0.075, 0.16)
## La llama guardada: su tamaño, su luz, su forma (la fase del ruido, que no corre) y lo que
## tarda en entrar y en irse.
const LLAMA_QUIETA := Vector2(0.050, 0.105)
const ENERGIA_QUIETA := 0.75
const QUIETA_FASE := 0.31
const GUARDA_S := 0.18
const LLAMA_VELITA := Vector2(0.036, 0.10)
const LLAMA_ALBA := Vector2(0.042, 0.12)
const LLAMA_ANIMA := Vector2(0.055, 0.09)
## La ánima apagada: una brasa chica en su copa (lo apagada que está la llama:
## 1 = no se ve).
const ANIMA_APAGADA := 0.78
const ENERGIA_LLAMA := 1.7
const ENERGIA_ANIMA := 1.1

## LA ESQUILA: lo que se inclina con la carga, cómo brilla al cargarse, cómo
## tiembla armada, cuánto tarda en voltear.
const INCLINA_MAX := 25.0
const BRILLO_CARGA := 0.32
const TIEMBLA_GRADOS := 3.0
const TIEMBLA_HZ := 8.0
const VOLTEA_S := 0.6
const BRILLO_ARMADA := 1.4

## EL JIRÓN: lo que dura, lo ancho (en el mundo; y en el candelero, si va de la
## esquila), el color, de dónde sale, a qué distancia del ojo acaba (por el rayo
## que pasa por la llama) y por debajo de qué fracción del alto de la pantalla
## nace (las pistas de texto salen arriba, hasta y ≈ 65 px de 1080).
const JIRON_S := 0.6
const JIRON_ANCHO := 0.03
const JIRON_ANCHO_ESQUILA := 0.022
const JIRON_COLOR := Color(1.0, 0.80, 0.45)
## La boca de la campana mayor (el eje de `atrezzo.gd`, EJE_CAMPANA, y 0,62 más abajo).
const BOCA_CAMPANA := Vector3(1.60, 1.33, 7.42)
const JIRON_HONDO := 2.5
const JIRON_Y_MIN := 0.12

## LA GOTA: lo que dura, cuántas a la vez y lo que se queda aplastada en el pie.
const GOTA_S := 0.5
const GOTAS := 2
const GOTA_QUEDA := 0.4
## EL HUMO: cuántas bocanadas, cada cuánto salen, lo que dura cada una y lo que sube.
const HUMOS := 16
const HUMO_CADA := 0.06
const HUMO_VIDA := 2.2
const HUMO_SUBE := 0.30
## LAS CHISPAS del derrame: cuántas, lo que dura cada una y cómo caen.
const CHISPAS := 12
const CHISPA_VIDA := 0.9
const CHISPA_CAE := 1.1
const CHISPA_TAM := Vector2(0.03, 0.055)
## Armada, la esquila suelta una chispa suelta cada tanto (el derrame, todas).
const CHISPA_ARMADA_CADA := 0.22

## LOS COLORES, en sRGB (se pasan a lineal al hornear).
const C_HIERRO := Color(0.40, 0.375, 0.37)
const C_HIERRO_FILO := Color(0.70, 0.64, 0.56)
const C_CERA := Color(0.90, 0.84, 0.70)
const C_BRONCE := Color(0.80, 0.58, 0.26)
const TINTE_ALBA := Color(1.06, 0.80, 0.70)
## La velita sin encender, en gris de hollín: se distingue sin llama.
const GRIS_APAGADA := 0.55
## De dónde viene la luz horneada (en el marco del candelero).
const LUZ_HORNEADA := Vector3(0.45, 0.85, 0.55)

const SOLIDO := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;

// UNA NOCHE · candelero · lo sólido (hierro, cera, bronce). El color de vértice
// ya trae su luz horneada (en lineal); la instancia trae un tinte (rgb) y cuánto
// se enciende (a), que se suma en `brillo` donde el vértice lo deja (COLOR.a).
// `luz` deshace lo que la sala oscurece con la exposición.
uniform vec3 brillo : source_color = vec3(1.0, 0.55, 0.2);
uniform float luz = 1.0;
varying vec4 v_inst;

void vertex() {
	v_inst = INSTANCE_CUSTOM;
}

void fragment() {
	ALBEDO = (COLOR.rgb * v_inst.rgb + brillo * (v_inst.a * COLOR.a)) * luz;
}
"""

const HUMO := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

// UNA NOCHE · candelero · el humo al apagarse. Una bocanada que mira a la cámara;
// el borde se deshace con el ruido de la casa (se lee, no se calcula).
uniform sampler2D tex_ruido : filter_linear_mipmap, repeat_enable;
uniform vec3 color : source_color = vec3(0.62, 0.62, 0.66);
uniform float luz = 1.0;
varying float v_vida;
varying float v_fase;

void vertex() {
	v_vida = INSTANCE_CUSTOM.x;
	v_fase = INSTANCE_CUSTOM.y;
	mat4 mv = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1],
			INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	mv = mv * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
			vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
			vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
			vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_MATRIX = mv;
}

void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	float n = texture(tex_ruido, UV * 0.6 + vec2(v_fase, v_fase * 0.7 - TIME * 0.15)).r;
	float a = (1.0 - smoothstep(0.25, 1.0, r + (n - 0.5) * 0.6));
	float vida = smoothstep(0.0, 0.12, v_vida) * (1.0 - smoothstep(0.35, 1.0, v_vida));
	ALBEDO = color * luz;
	ALPHA = clamp(a * vida * 0.55, 0.0, 1.0);
}
"""

## La línea de la llama del atrezzo que la deja de pie con la vertical del
## MUNDO, y la que la deja de pie con la del candelero: colgado de la cámara, la
## del mundo lo tuerce.
const LLAMA_LADO_MUNDO := "vec3 lado = cross(vec3(0.0, 1.0, 0.0), a_cam);"
const LLAMA_LADO_PROPIO := "vec3 lado = cross(normalize(MODEL_MATRIX[1].xyz), a_cam);"

# ------------------------------------------------------------------ lo de fuera

var alto := 1.0
var carga := 0.0
var armada := false
var encendida := false
var terminada := false
var alba := false
var baja := false
var animas := 0.0
var horas := 0
var horas_alba := 4
var compensa := 1.0
var brillo := 1.0
## LA LLAMA GUARDADA (la mejora del PABILO, mientras la bola va por un raíl): la del cirio se
## cambia por otra pálida, más chica y QUIETA del todo, que se lee como «ahora no arde». Con
## false (siempre, sin esa mejora) no se crea nada.
var guardada := false
## La campanilla (la esquila con su horca, su badajo y sus chispas): `[sala]
## campanilla`. Escondida no se ve, no suelta chispas, no cuenta en la caja y el
## jirón no sale de ella. Sus sonidos no son de aquí: no se tocan.
var campanilla := false
## Si el jirón del toque sale de la campana del suelo (`[sala] disco`) y de qué
## punto del mundo (el disco de la planta donde está la bola).
var disco := false
var origen_jiron := Vector3.ZERO
## El centro del disco de la OTRA planta: si el de la bola no está en pantalla y
## este sí, el jirón sale de aquí antes que de la campana grande.
var origen_jiron_otro := Vector3.ZERO

# ------------------------------------------------------------------ por dentro

var _mundo: Nucleo
var _calidad := 0
## La cámara de la que cuelga (null hasta el primer cuadro con cámara).
var _cam: Camera3D = null
## El sitio del candelero en el espacio de la cámara, con su giro y su escala.
var _xf: Array[Transform3D] = [Transform3D()]
## Lo que se ha montado (para contar, colgar y esconder).
var _mios: Array[GeometryInstance3D] = []

var _mm_hierro: MultiMesh
var _mm_cera: MultiMesh
var _mm_esquila: MultiMesh
var _mm_llamas: MultiMesh
var _mm_animas: MultiMesh
var _mm_humo: MultiMesh
var _mat_hierro: ShaderMaterial
var _mat_cera: ShaderMaterial
var _mat_esquila: ShaderMaterial
var _mat_llama: ShaderMaterial
## La llama guardada: null hasta la primera vez que hace falta. `_guarda`, 0 (arde) → 1.
var _mm_quieta: MultiMesh = null
var _mat_quieta: ShaderMaterial = null
var _guarda := 0.0
var _mat_anima: ShaderMaterial
var _mat_humo: ShaderMaterial
var _jiron_malla: ImmediateMesh
var _mat_jiron: ShaderMaterial
var _mi_jiron: MeshInstance3D

## Los índices de cada cosa en su MultiMesh.
const CERA_N := 1 + (MAX_HORAS + 1) + GOTAS     # cirio, velitas, gotas
const LLAMAS_N := 1 + (MAX_HORAS + 1) + CHISPAS # cirio, velitas, chispas
const I_CHISPA := 1 + (MAX_HORAS + 1)

## Lo que se ve ahora (suavizado).
var _alto_visto := CIRIO_MIN * ALTO_CIRIO
var _inclina := 0.0
var _vuelta := -1.0          # s desde que empezó a voltear; <0 quieta
var _patada := 0.0           # un golpe suelto en la esquila (derrame)
var _brillo_esquila := 0.0
var _prende := 1.0           # 0 → 1: la llama del cirio prendiendo
var _encendida_vista := false
var _apagada_vista := false
var _sputter := 0.0          # la llama se agacha un momento (la gota)
var _aviva := 0.0            # fogonazo del cirio (el toque)
var _aviva_velita: Array[float] = []
var _jiron_t := -1.0
var _jiron_vertices := 0
var _jiron_de_campana := false
## El punto del mundo de donde sale el jirón (la boca de la campana o el disco).
var _jiron_origen := BOCA_CAMPANA
## Lo que la campanilla enseña ahora (la horca va en la malla del hierro: se
## rehace al cambiar).
var _campanilla_vista := false
var _mmi_esquila: MultiMeshInstance3D = null
var _gotas: Array[Dictionary] = []
var _humos: Array[Dictionary] = []
var _humo_quedan := 0
var _humo_reloj := 0.0
var _chispas: Array[Dictionary] = []
var _reloj_chispa := 0.0
var _azar := RandomNumberGenerator.new()

func montar(mundo: Node3D) -> void:
	_mundo = mundo as Nucleo
	_azar.seed = 9031
	for k in MAX_HORAS + 1:
		_aviva_velita.append(0.0)
	for k in GOTAS:
		_gotas.append({"t": -1.0, "lado": 0.0})
	for k in HUMOS:
		_humos.append({"t": -1.0, "pos": Vector3.ZERO, "deriva": Vector3.ZERO, "fase": 0.0})
	for k in CHISPAS:
		_chispas.append({"t": -1.0, "pos": Vector3.ZERO, "vel": Vector3.ZERO})
	_montar_solidos()
	_montar_llamas()
	_montar_humo()
	_montar_jiron()
	# El cirio nace en su alto (no en el de la variable por defecto).
	_alto_visto = _alto_cirio()
	actualizar(0.0)

func calidad(n: int) -> void:
	_calidad = clampi(n, 0, 2)

## Se ve o no, entero (lo esconde la escena con `[ayuda] vela_2d = true`, por
## `mundo_noche.ver_candelero`; también las sondas y el visor). Lo que nace
## después (el jirón, una gota, las chispas, el humo) va en estos mismos nodos, y
## colgarse de otra cámara no los vuelve a enseñar. No toca las capas: la carga
## por partes de la escena las guarda y las devuelve.
func ver(si: bool) -> void:
	for gi in _mios:
		if is_instance_valid(gi):
			gi.visible = si

# ----------------------------------------------------------------- el ancla

## Cuelga lo suyo de la cámara. Se llama sola en el primer cuadro con cámara (y si
## el mundo cambia de cámara). Las capas no se tocan: si la escena las tiene
## guardadas para la carga por partes, las devuelve ella.
func anclar(cam: Camera3D) -> void:
	_cam = cam
	for gi in _mios:
		if not is_instance_valid(gi):
			continue
		var padre := gi.get_parent()
		if padre == cam:
			continue
		if padre != null:
			padre.remove_child(gi)
		cam.add_child(gi)
	_mi_jiron.transform = Transform3D.IDENTITY
	if not RenderingServer.frame_pre_draw.is_connected(_antes_de_dibujar):
		RenderingServer.frame_pre_draw.connect(_antes_de_dibujar)
	_colocar()

func _anclado() -> bool:
	return _cam != null and is_instance_valid(_cam) and _cam.is_inside_tree()

func _buscar_camara() -> void:
	if _mundo == null or not _mundo.is_inside_tree():
		return
	var cam := _mundo.get_viewport().get_camera_3d()
	if cam != null and cam != _cam:
		anclar(cam)

## Justo antes de dibujar, con la cámara ya puesta en este cuadro.
func _antes_de_dibujar() -> void:
	if not _anclado():
		return
	_colocar()
	_dibujar_jiron()

## Lo que mide la pantalla de la cámara: ancho, alto y tan(fov/2).
func _pantalla() -> Vector3:
	var tam := _cam.get_viewport().get_visible_rect().size
	return Vector3(maxf(tam.x, 1.0), maxf(tam.y, 1.0), tan(deg_to_rad(_cam.fov) * 0.5))

## El sitio en el espacio de la cámara, desde el punto de la pantalla.
func _colocar() -> void:
	if not _anclado():
		return
	var p := _pantalla()
	var w := p.x
	var h := p.y
	var mitad := p.z
	var f := h / ALTO_REF
	var u := ANCLA_PX.x * f
	var v := h - (ALTO_REF - ANCLA_PX.y) * f
	var d := PROFUNDIDAD
	var x := (u - w * 0.5) / (h * 0.5) * d * mitad
	var y := (h * 0.5 - v) / (h * 0.5) * d * mitad
	var s := K_PX * d * mitad / (ALTO_REF * 0.5)
	# De cara al ojo (sin la deformación de estar a un lado) y luego el giro y el
	# cabeceo.
	var cara_y := atan2(-x, d)
	var cara_x := atan2(y, d)
	var b := Basis(Vector3.UP, cara_y + deg_to_rad(GIRO)) \
		* Basis(Vector3.RIGHT, cara_x + deg_to_rad(CABECEO))
	_xf[0] = Transform3D(b * Basis.from_scale(Vector3.ONE * s), Vector3(x, y, -d))
	for gi in _mios:
		if gi != _mi_jiron and is_instance_valid(gi):
			gi.transform = _xf[0]

## Un punto del marco del candelero, en fracción de la pantalla (x a la derecha,
## y hacia abajo).
func _a_pantalla(local: Vector3) -> Vector2:
	if not _anclado():
		return Vector2(-1.0, -1.0)
	var p := _pantalla()
	var c := _xf[0] * local
	var hondo := maxf(-c.z, 0.001)
	var sx := c.x / hondo / p.z * (p.y * 0.5)
	var sy := c.y / hondo / p.z * (p.y * 0.5)
	return Vector2((p.x * 0.5 + sx) / p.x, (p.y * 0.5 - sy) / p.y)

## La punta de la llama del cirio (sin llama, la punta del cirio), en el marco
## del candelero.
func _punta_local() -> Vector3:
	var arriba := Y_PLATO + 0.004 + _alto_visto
	if _arde():
		return Vector3(0.0, arriba - 0.006 + LLAMA_CIRIO.y * 0.85, 0.0)
	return Vector3(0.0, arriba, 0.0)

# ------------------------------------------------------------------- preguntas

## Dónde está la punta de la llama del cirio, en fracción de la pantalla (x de 0 a
## 1 hacia la derecha, y de 0 a 1 hacia abajo). Sin llama, la punta del cirio.
func llama_en_pantalla() -> Vector2:
	_colocar()
	return _a_pantalla(_punta_local())

## La caja del candelero entero (con el cirio a tope y su llama), en fracción de
## la pantalla. No cambia con la vela: sirve para apartar de ella lo que se pinte.
func candelero_en_pantalla() -> Rect2:
	_colocar()
	if not _anclado():
		return Rect2()
	var caja := Rect2(_a_pantalla(Vector3(0.0, 0.0, 0.0)), Vector2.ZERO)
	for p in _contorno():
		caja = caja.expand(_a_pantalla(p))
	return caja

## Los puntos que tocan el borde de lo que se ve del candelero (en su marco): el
## pie, las puntas del travesaño, las copas y las ánimas de los extremos, la
## repisa y sus velitas con llama, el plato, el cirio a tope con su llama, la horca
## y la esquila, quieta e inclinada del todo.
func _contorno() -> Array[Vector3]:
	var pts: Array[Vector3] = []
	for a in 16:
		var d := Vector3(cos(TAU * a / 16.0), 0.0, sin(TAU * a / 16.0))
		pts.append(d * (R_PIE + 0.004))
		pts.append(d * R_PLATO + Vector3(0.0, Y_PLATO + 0.012, 0.0))
		pts.append(d * R_CIRIO + Vector3(0.0, Y_PLATO + 0.004 + ALTO_CIRIO, 0.0))
	var xa := X_ANIMAS[X_ANIMAS.size() - 1] + PUNTA_TRAVESANO + 0.018
	for lado: float in [-1.0, 1.0]:
		pts.append(Vector3(lado * xa, Y_ANIMAS - 0.012, 0.0))
		pts.append(Vector3(lado * xa, Y_ANIMAS + 0.012, 0.0))
		var xc := X_ANIMAS[0 if lado < 0.0 else X_ANIMAS.size() - 1]
		for z: float in [-R_COPA, R_COPA]:
			pts.append(Vector3(xc + lado * R_COPA, Y_ANIMAS + 0.004 + ALTO_COPA, z))
		pts.append(Vector3(xc + lado * LLAMA_ANIMA.x * 0.5, Y_ANIMAS + ALTO_COPA + LLAMA_ANIMA.y, 0.0))
	for z: float in [-0.027, 0.027]:
		pts.append(Vector3(ESTANTE_X0 - 0.014, ESTANTE_Y - 0.011, z))
		pts.append(Vector3(ESTANTE_X0 - 0.014, ESTANTE_Y + 0.007, z))
	var n := _horas_velitas() + 1
	for k in n:
		var es_alba := k == n - 1
		var h := ALTO_ALBA if es_alba else ALTO_VELITA
		var tl := LLAMA_ALBA if es_alba else LLAMA_VELITA
		var p := _sitio_velita(k, n)
		pts.append(p + Vector3(-tl.x * 0.5, h + tl.y, 0.0))
		pts.append(p + Vector3(tl.x * 0.5, h + tl.y, 0.0))
	var arriba := Y_PLATO + 0.004 + ALTO_CIRIO
	pts.append(Vector3(-LLAMA_CIRIO.x * 0.5, arriba + LLAMA_CIRIO.y, 0.0))
	pts.append(Vector3(LLAMA_CIRIO.x * 0.5, arriba + LLAMA_CIRIO.y, 0.0))
	if not _campanilla_vista:
		return pts
	pts.append(Vector3(X_HORCA + 0.012, Y_HORCA + 0.016, 0.0))
	pts.append(Vector3(X_HORCA + 0.008, Y_PLATO - 0.02, 0.0))
	# La esquila: su campana (radio 0,035 y 0,062 de alto, por ESQUILA_ESCALA).
	for grados: float in [0.0, INCLINA_MAX]:
		var b := Basis(Vector3.BACK, deg_to_rad(grados)) * Basis.from_scale(Vector3.ONE * ESQUILA_ESCALA)
		for q: Vector3 in [Vector3(-0.036, -0.062, 0.0), Vector3(0.036, -0.062, 0.0),
				Vector3(-0.018, -0.01, 0.0), Vector3(0.018, -0.01, 0.0), Vector3(0.0, -0.075, 0.0)]:
			pts.append(ESQUILA_EJE + b * q)
	return pts

## Llamadas de dibujo, triángulos y mallas del candelero.
func contar() -> Dictionary:
	var mallas := 0
	var triangulos := 0
	var llamadas := 0
	for gi in _mios:
		if not is_instance_valid(gi) or not gi.visible:
			continue
		if gi == _mi_jiron:
			# Una tira: dos triángulos por tramo, cuando la hay.
			if _jiron_vertices > 2:
				mallas += 1
				llamadas += 1
				triangulos += _jiron_vertices - 2
			continue
		var mm := (gi as MultiMeshInstance3D).multimesh
		var n := mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count
		if n <= 0:
			continue
		mallas += 1
		llamadas += mm.mesh.get_surface_count()
		triangulos += _triangulos(mm.mesh) * n
	return {"mallas": mallas, "triangulos": triangulos, "llamadas": llamadas}

static func _triangulos(m: Mesh) -> int:
	var t := 0
	for s in m.get_surface_count():
		var arr := m.surface_get_arrays(s)
		var idx: Variant = arr[Mesh.ARRAY_INDEX]
		if idx is PackedInt32Array and (idx as PackedInt32Array).size() > 0:
			t += int(float((idx as PackedInt32Array).size()) / 3.0)
		else:
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			t += int(float(v.size()) / 3.0)
	return t

# ------------------------------------------------------------------- los sucesos

## Un toque de campana: la esquila voltea, la llama se aviva y un jirón de luz
## baja de la campana mayor (si se ve) o de la esquila a la llama. `segundos` es
## lo que ha dado de vela (cuanto más, más fogonazo).
func toque(segundos: float) -> void:
	_vuelta = 0.0
	_aviva = clampf(0.5 + segundos / 20.0, 0.5, 1.4)
	_jiron_t = 0.0
	# De dónde sale el jirón: del disco del suelo de la planta de la bola si lo hay
	# y cae en el plano; si no, del disco de la otra planta si cae en el plano; si
	# no, de la campana grande si se ve; si no, de la esquila si está puesta; y si
	# no, no hay jirón.
	if disco and _anclado() and _cam.is_position_in_frustum(origen_jiron):
		_jiron_de_campana = true
		_jiron_origen = origen_jiron
	elif disco and _anclado() and _cam.is_position_in_frustum(origen_jiron_otro):
		_jiron_de_campana = true
		_jiron_origen = origen_jiron_otro
	elif _campana_a_la_vista():
		_jiron_de_campana = true
		_jiron_origen = BOCA_CAMPANA
	elif campanilla:
		_jiron_de_campana = false
	else:
		_jiron_t = -1.0

## Cae una gota de cera del cirio (como mucho dos a la vez).
func gota() -> void:
	for g in _gotas:
		if float(g["t"]) < 0.0:
			g["t"] = 0.0
			g["lado"] = _azar.randf_range(-0.6, 0.6)
			_sputter = 1.0
			return

## Se derrama repique: la esquila da un respingo y le caen chispas.
func derrame() -> void:
	if not campanilla:
		return
	_patada = 1.0
	for c in _chispas:
		_soltar_chispa(c, _azar.randf_range(0.0, 0.12), 1.0)

## Una chispa de la boca de la esquila: sale dentro de `espera` s, con `fuerza`.
func _soltar_chispa(c: Dictionary, espera: float, fuerza: float) -> void:
	var boca := _boca_esquila(_inclina)
	c["t"] = -espera - 0.0001
	c["pos"] = boca + Vector3(_azar.randf_range(-0.02, 0.02), 0.0, _azar.randf_range(-0.01, 0.01))
	c["vel"] = Vector3(_azar.randf_range(-0.30, 0.30), _azar.randf_range(0.05, 0.40), 0.0) * fuerza

## Se prende la llama del cirio (si ya ardía, no pasa nada).
func encender() -> void:
	if not _encendida_vista:
		_encendida_vista = true
		_prende = 0.0

## Se apaga: la llama se va y sale un hilo de humo.
func apagar() -> void:
	_apagada_vista = true
	_humo_quedan = HUMOS
	_humo_reloj = 0.0

## Se cumple la hora `n`: su velita prende con un fogonazo (la enciende `horas`).
func hora(n: int) -> void:
	_aviva_velita[clampi(n - 1, 0, MAX_HORAS)] = 1.0

## Todo como al empezar: el cirio sin llama, la esquila quieta, ningún efecto.
func reiniciar() -> void:
	_guarda = 0.0
	_encendida_vista = false
	_apagada_vista = false
	_prende = 1.0
	_vuelta = -1.0
	_patada = 0.0
	_aviva = 0.0
	_sputter = 0.0
	_jiron_t = -1.0
	_humo_quedan = 0
	for g in _gotas:
		g["t"] = -1.0
	for h in _humos:
		h["t"] = -1.0
	for c in _chispas:
		c["t"] = -1.0
	for k in _aviva_velita.size():
		_aviva_velita[k] = 0.0
	_alto_visto = _alto_cirio()
	_inclina = carga * INCLINA_MAX

## La campana mayor se ve si el atrezzo no la ha escondido y cae en el plano.
func _campana_a_la_vista() -> bool:
	var atrezzo: Object = _mundo.modulo("atrezzo")
	if atrezzo != null and bool(atrezzo.get("_desde_arriba")):
		return false
	# Apagada o fuera (`[sala] campana_grande` 1 o 0), de ella no sale nada.
	if atrezzo != null and atrezzo.has_method("campana_luce") and not bool(atrezzo.call("campana_luce")):
		return false
	return _anclado() and _cam.is_position_in_frustum(BOCA_CAMPANA)

# ------------------------------------------------------------------ cada cuadro

func actualizar(delta: float) -> void:
	if not _anclado():
		_buscar_camara()
	elif _mundo.get_viewport().get_camera_3d() != _cam:
		_buscar_camara()
	_colocar()
	_poner_campanilla()
	var t := _mundo.tiempo
	if encendida and not _encendida_vista:
		encender()
	if not encendida and not terminada and _encendida_vista and _prende >= 1.0:
		# Otra noche (o una noche quieta sin encender): sin llama, sin humo.
		_encendida_vista = false
	if terminada and not _apagada_vista:
		apagar()
	if not terminada and _apagada_vista:
		_apagada_vista = false
	_prende = minf(_prende + delta / 0.45, 1.0)
	_guarda = move_toward(_guarda, 1.0 if guardada and _arde() else 0.0, delta / GUARDA_S)
	_sputter = maxf(_sputter - delta / 0.35, 0.0)
	_aviva = maxf(_aviva - delta * 1.6, 0.0)
	_patada = maxf(_patada - delta * 3.0, 0.0)
	for k in _aviva_velita.size():
		_aviva_velita[k] = maxf(_aviva_velita[k] - delta * 1.2, 0.0)
	# El cirio crece o baja sin saltos (un toque lo hace CRECER a la vista).
	_alto_visto = move_toward(_alto_visto, _alto_cirio(), delta * 0.9)
	_mover_esquila(delta, t)
	_mover_gotas(delta)
	_poner_cera()
	_poner_llamas(t)
	_mover_chispas(delta)
	_poner_animas()
	_mover_humo(delta)
	if _jiron_t >= 0.0:
		_jiron_t += delta
		if _jiron_t > JIRON_S + 0.25:
			_jiron_t = -1.0
	_dibujar_jiron()
	var b := clampf(brillo, 0.0, 1.0)
	_mat_llama.set_shader_parameter("energia", ENERGIA_LLAMA * compensa * b)
	_mat_anima.set_shader_parameter("energia", ENERGIA_ANIMA * compensa * b)
	_mat_hierro.set_shader_parameter("luz", pow(compensa, PARTE_HIERRO) * b)
	_mat_esquila.set_shader_parameter("luz", pow(compensa, PARTE_HIERRO) * b)
	_mat_cera.set_shader_parameter("luz", pow(compensa, PARTE_CERA) * b)
	_mat_humo.set_shader_parameter("luz", compensa)
	_mat_jiron.set_shader_parameter("energia", 2.4 * compensa)

func _alto_cirio() -> float:
	return lerpf(CIRIO_MIN, 1.0, clampf(alto, 0.0, 1.0)) * ALTO_CIRIO

func _arde() -> bool:
	return _encendida_vista and not _apagada_vista

# ---------------------------------------------------------------- la esquila

func _mover_esquila(delta: float, t: float) -> void:
	var c := clampf(carga, 0.0, 1.0)
	var objetivo := c * INCLINA_MAX
	if armada:
		objetivo = INCLINA_MAX
	_inclina = lerpf(_inclina, objetivo, 1.0 - exp(-6.0 * delta))
	var ang := _inclina
	if armada:
		ang += TIEMBLA_GRADOS * sin(t * TAU * TIEMBLA_HZ)
	ang += _patada * 14.0 * sin(t * 40.0)
	if _vuelta >= 0.0:
		_vuelta += delta
		var f := clampf(_vuelta / VOLTEA_S, 0.0, 1.0)
		ang += 360.0 * (f * f * (3.0 - 2.0 * f))
		if _vuelta >= VOLTEA_S:
			_vuelta = -1.0
	# Se enciende con la carga (llena, dorada); armada, clara y latiendo.
	var luce := BRILLO_CARGA * pow(c, 1.5)
	if armada:
		luce = BRILLO_ARMADA * (0.75 + 0.25 * sin(t * 5.0))
	if _vuelta >= 0.0:
		luce = maxf(luce, BRILLO_ARMADA * 1.2)
	_brillo_esquila = lerpf(_brillo_esquila, luce, 1.0 - exp(-10.0 * delta))
	var xf := Transform3D(Basis(Vector3.BACK, deg_to_rad(ang)).scaled(Vector3.ONE * ESQUILA_ESCALA), ESQUILA_EJE)
	_mm_esquila.set_instance_transform(0, xf)
	_mm_esquila.set_instance_custom_data(0, Color(1.0, 1.0, 1.0, _brillo_esquila))

## La boca de la esquila con esta inclinación, en el marco del candelero.
func _boca_esquila(grados: float) -> Vector3:
	return ESQUILA_EJE + Basis(Vector3.BACK, deg_to_rad(grados)) * Vector3(0.0, -0.055 * ESQUILA_ESCALA, 0.0)

# ---------------------------------------------------------------- la cera

## Dónde va la velita `k` de `n` (la última es la del alba), en la repisa.
func _sitio_velita(k: int, n: int) -> Vector3:
	var paso := (ESTANTE_X1 - ESTANTE_X0) / float(maxi(n, 1))
	return Vector3(ESTANTE_X0 + paso * (float(k) + 0.5), ESTANTE_Y + 0.004, 0.0)

func _horas_velitas() -> int:
	return clampi(horas_alba - 1, 0, MAX_HORAS)

func _poner_cera() -> void:
	var nh := _horas_velitas()
	var n := nh + 1
	var se_ve_alba := horas >= horas_alba - 1 or alba
	# Lo que no se ve, encogido en el pie.
	var nada := Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.ZERO)
	# El cirio.
	_mm_cera.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3(R_CIRIO, _alto_visto, R_CIRIO)),
		Vector3(0.0, Y_PLATO + 0.004, 0.0)))
	var calor := (0.55 + 0.25 * _aviva) * (1.0 - 0.85 * _guarda) if _arde() else 0.0
	_mm_cera.set_instance_custom_data(0, Color(1.0, 1.0, 1.0, calor))
	# Las velitas: las de hora (encendida o no) y la del alba.
	for k in MAX_HORAS + 1:
		var j := 1 + k
		var es_alba := k == nh
		if k > nh or (es_alba and not se_ve_alba):
			_mm_cera.set_instance_transform(j, nada)
			continue
		var r := R_ALBA if es_alba else R_VELITA
		var h := ALTO_ALBA if es_alba else ALTO_VELITA
		_mm_cera.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3(r, h, r)), _sitio_velita(k, n)))
		var lit := (alba if es_alba else horas > k)
		var tinte := TINTE_ALBA if es_alba else Color(1.0, 1.0, 1.0)
		var gris := 1.0 if lit else GRIS_APAGADA
		_mm_cera.set_instance_custom_data(j, Color(tinte.r * gris, tinte.g * gris, tinte.b * gris, 0.5 if lit else 0.0))
	# Las gotas.
	for k in GOTAS:
		var j := 1 + MAX_HORAS + 1 + k
		var g := _gotas[k]
		var gt: float = g["t"]
		if gt < 0.0:
			_mm_cera.set_instance_transform(j, nada)
			continue
		_mm_cera.set_instance_transform(j, _gota_en(gt, float(g["lado"])))
		_mm_cera.set_instance_custom_data(j, Color(1.15, 1.1, 1.0, 0.7))

## Las gotas corren: GOTA_S de caída y, aplastada en el pie, GOTA_QUEDA más.
func _mover_gotas(delta: float) -> void:
	for g in _gotas:
		var gt: float = g["t"]
		if gt < 0.0:
			continue
		gt += delta
		g["t"] = gt if gt < GOTA_S + GOTA_QUEDA else -1.0

## La gota a los `gt` segundos: resbala por el cirio, se suelta del borde del
## plato y cae al pie, donde se aplasta. `lado` la gira un poco.
func _gota_en(gt: float, lado: float) -> Transform3D:
	var dir := Basis(Vector3.UP, lado) * Vector3(0.0, 0.0, 1.0)
	var arriba := Y_PLATO + 0.004 + _alto_visto
	var t1 := GOTA_S * 0.42
	var t2 := GOTA_S * 0.9
	if gt < t1:
		var f := gt / t1
		var y := lerpf(arriba - 0.005, Y_PLATO + 0.012, f * f)
		return Transform3D(Basis.from_scale(Vector3(0.02, 0.04, 0.02)), dir * (R_CIRIO + 0.004) + Vector3(0.0, y, 0.0))
	if gt < t2:
		var f := (gt - t1) / (t2 - t1)
		var y := lerpf(Y_PLATO, Y_PIE - 0.01, f * f)
		var r := lerpf(R_CIRIO + 0.004, 0.075, minf(f * 4.0, 1.0))
		return Transform3D(Basis.from_scale(Vector3(0.019, 0.046, 0.019)), dir * r + Vector3(0.0, y, 0.0))
	return Transform3D(Basis.from_scale(Vector3(0.04, 0.007, 0.04)), dir * 0.075 + Vector3(0.0, Y_PIE - 0.015, 0.0))

# ---------------------------------------------------------------- las llamas

func _poner_llamas(t: float) -> void:
	var nh := _horas_velitas()
	var n := nh + 1
	# La del cirio.
	var arde := _arde()
	var tiembla := 0.0
	if arde and baja:
		# VELA BAJA: la llama tiembla, se agacha y se aviva a sacudidas.
		tiembla = 0.5 + 0.5 * sin(t * 23.0) * sin(t * 7.1 + 1.3)
	var apagada := 1.0
	if arde:
		apagada = 1.0 - _prende
		apagada = maxf(apagada, _sputter * 0.45 + tiembla * 0.35)
	var aviva := _aviva + (1.0 - _prende) * 1.5 * (1.0 if arde else 0.0)
	var punta := Vector3(0.0, Y_PLATO + 0.004 + _alto_visto - 0.006, 0.0)
	if _guarda > 0.0 or _mm_quieta != null:
		_poner_quieta(punta)
		apagada = maxf(apagada, _guarda)
	_poner_llama(0, punta, LLAMA_CIRIO, aviva, apagada)
	# Las de las velitas.
	for k in MAX_HORAS + 1:
		var es_alba := k == nh
		var lit := k <= nh and (alba if es_alba else horas > k)
		var h := ALTO_ALBA if es_alba else ALTO_VELITA
		var p := _sitio_velita(mini(k, nh), n) + Vector3(0.0, h - 0.004, 0.0)
		var tl := LLAMA_ALBA if es_alba else LLAMA_VELITA
		_poner_llama(1 + k, p, tl, _aviva_velita[k] * 1.5, 0.0 if lit else 1.0)

## La llama guardada, en el sitio de la del cirio: entra según `_guarda` y no se mueve.
func _poner_quieta(punta: Vector3) -> void:
	if _mm_quieta == null:
		_montar_quieta()
	_mm_quieta.visible_instance_count = 1 if _guarda > 0.0 else 0
	_mm_quieta.set_instance_transform(0, Transform3D(Basis.from_scale(
		Vector3(LLAMA_QUIETA.x, LLAMA_QUIETA.y, 1.0)), punta))
	_mm_quieta.set_instance_custom_data(0, Color(QUIETA_FASE, 0.0, 1.0 - _guarda, 0.0))
	_mat_quieta.set_shader_parameter("energia", ENERGIA_QUIETA * compensa * clampf(brillo, 0.0, 1.0))

## ¿Se ve la llama guardada? Para las sondas.
func quieta_a_la_vista() -> bool:
	return _mm_quieta != null and _mm_quieta.visible_instance_count > 0 and _guarda > 0.0

func _poner_llama(i: int, donde: Vector3, tam: Vector2, aviva: float, apagada: float) -> void:
	_mm_llamas.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(tam.x, tam.y, 1.0)), donde))
	var c := _mm_llamas.get_instance_custom_data(i)
	_mm_llamas.set_instance_custom_data(i, Color(c.r, aviva, apagada, 0.0))

## Las chispas del derrame: llamitas que saltan de la boca de la esquila y caen.
func _mover_chispas(delta: float) -> void:
	if armada and _vuelta < 0.0 and campanilla:
		_reloj_chispa -= delta
		if _reloj_chispa <= 0.0:
			_reloj_chispa += CHISPA_ARMADA_CADA
			for c in _chispas:
				if float(c["t"]) < -0.5:
					_soltar_chispa(c, 0.0, 0.5)
					break
	else:
		_reloj_chispa = 0.0
	for k in CHISPAS:
		var c := _chispas[k]
		var ct: float = c["t"]
		var i := I_CHISPA + k
		if ct < -0.5:
			_poner_llama(i, Vector3.ZERO, Vector2.ONE * 0.0001, 0.0, 1.0)
			continue
		ct += delta
		c["t"] = ct
		if ct < 0.0:
			# Esperando su turno (no salen todas en el mismo cuadro).
			_poner_llama(i, Vector3.ZERO, Vector2.ONE * 0.0001, 0.0, 1.0)
			continue
		if ct >= CHISPA_VIDA:
			c["t"] = -1.0
			_poner_llama(i, Vector3.ZERO, Vector2.ONE * 0.0001, 0.0, 1.0)
			continue
		var vel: Vector3 = c["vel"]
		vel.y -= CHISPA_CAE * delta
		c["vel"] = vel
		var pos: Vector3 = c["pos"] + vel * delta
		c["pos"] = pos
		var vida := ct / CHISPA_VIDA
		_poner_llama(i, pos, CHISPA_TAM * (1.0 - 0.5 * vida), 1.2 * (1.0 - vida), smoothstep(0.5, 1.0, vida))

func _poner_animas() -> void:
	var lit := clampi(floori(6.0 * clampf(animas, 0.0, 1.0) + 1e-6), 0, 6)
	# De izquierda a derecha, como se cuenta. Una sola escala: la del candelero.
	for k in 6:
		var p := Vector3(X_ANIMAS[k], Y_ANIMAS + ALTO_COPA - 0.004, 0.0)
		_mm_animas.set_instance_transform(k, Transform3D(
			Basis.from_scale(Vector3(LLAMA_ANIMA.x, LLAMA_ANIMA.y, 1.0)), p))
		var c := _mm_animas.get_instance_custom_data(k)
		_mm_animas.set_instance_custom_data(k, Color(c.r, 0.0, 0.0 if k < lit else ANIMA_APAGADA, 0.0))

# ---------------------------------------------------------------- el jirón

## La tira del jirón, en el espacio de la cámara (el jirón cuelga de ella sin
## giro ni escala). Se rehace justo antes de dibujar, con la cámara ya puesta.
func _dibujar_jiron() -> void:
	_jiron_malla.clear_surfaces()
	_jiron_vertices = 0
	if _jiron_t < 0.0 or not _anclado():
		return
	var a: Vector3
	var b: Vector3
	var arriba: Vector3
	var ancho: float
	var curva: float
	var punta := _xf[0] * _punta_local()
	if _jiron_de_campana:
		# De la boca de la campana (o del disco del suelo)...
		a = _cam.global_transform.affine_inverse() * _jiron_origen
		var p := _pantalla()
		var hondo := maxf(-a.z, 0.01)
		var y_max := (0.5 - JIRON_Y_MIN) * 2.0 * hondo * p.z
		a.y = minf(a.y, y_max)
		# ... al punto del mundo que cae detrás de la llama.
		b = punta * (JIRON_HONDO / maxf(-punta.z, 0.001))
		var dist := a.distance_to(b)
		ancho = JIRON_ANCHO * clampf(dist / 1.5, 0.6, 2.2)
		arriba = Vector3.UP
		curva = dist * 0.18 + 0.04
	elif not _campanilla_vista:
		return
	else:
		a = _xf[0] * _boca_esquila(_inclina)
		b = punta
		var esc := _xf[0].basis.get_scale().x
		ancho = JIRON_ANCHO_ESQUILA * esc
		arriba = _xf[0].basis.y.normalized()
		curva = a.distance_to(b) * 0.35
	var ctrl := (a + b) * 0.5 + arriba * curva
	# La cabeza llega a la llama a los JIRON_S; la cola la sigue y se recoge dentro.
	var f := clampf(_jiron_t / JIRON_S, 0.0, 1.0)
	var cabeza := 1.0 - (1.0 - f) * (1.0 - f)
	var cola := clampf(cabeza - 0.45, 0.0, 1.0)
	if _jiron_t > JIRON_S:
		cola = clampf(cola + (_jiron_t - JIRON_S) / 0.25 * (1.0 - cola), 0.0, 1.0)
	if cabeza - cola < 0.01:
		return
	var fuerza := 1.0 if _jiron_t <= JIRON_S else clampf(1.0 - (_jiron_t - JIRON_S) / 0.25, 0.0, 1.0)
	var col := Color(JIRON_COLOR.r * fuerza, JIRON_COLOR.g * fuerza, JIRON_COLOR.b * fuerza, 0.37)
	var n := 18
	_jiron_malla.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, _mat_jiron)
	for j in n + 1:
		var v := float(j) / float(n)
		var s := lerpf(cabeza, cola, v)
		var q := _bezier(a, ctrl, b, s)
		var q2 := _bezier(a, ctrl, b, clampf(s + 0.01, 0.0, 1.0))
		var tangente := q2 - q
		if tangente.length_squared() < 1.0e-12:
			tangente = b - a
		# De cara al ojo, que en el espacio de la cámara está en el origen.
		var lateral := tangente.cross(-q)
		if lateral.length_squared() < 1.0e-12:
			lateral = Vector3.RIGHT
		lateral = lateral.normalized() * ancho * (1.0 - 0.6 * v)
		_jiron_malla.surface_set_color(col)
		_jiron_malla.surface_set_uv(Vector2(0.0, v))
		_jiron_malla.surface_add_vertex(q - lateral)
		_jiron_malla.surface_set_color(col)
		_jiron_malla.surface_set_uv(Vector2(1.0, v))
		_jiron_malla.surface_add_vertex(q + lateral)
	_jiron_malla.surface_end()
	_jiron_vertices = (n + 1) * 2

static func _bezier(a: Vector3, c: Vector3, b: Vector3, s: float) -> Vector3:
	return a.lerp(c, s).lerp(c.lerp(b, s), s)

# ---------------------------------------------------------------- el humo

func _mover_humo(delta: float) -> void:
	if _humo_quedan > 0:
		_humo_reloj -= delta
		while _humo_quedan > 0 and _humo_reloj <= 0.0:
			_humo_reloj += HUMO_CADA
			_humo_quedan -= 1
			_soltar_humo()
	var nada := Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.ZERO)
	for i in _humos.size():
		var h := _humos[i]
		var ht: float = h["t"]
		if ht < 0.0:
			_mm_humo.set_instance_transform(i, nada)
			continue
		ht += delta
		h["t"] = ht
		var vida := ht / HUMO_VIDA
		if vida >= 1.0:
			h["t"] = -1.0
			_mm_humo.set_instance_transform(i, nada)
			continue
		var sube := HUMO_SUBE * vida
		var p: Vector3 = h["pos"] + Vector3.UP * sube + (h["deriva"] as Vector3) * vida \
			+ Vector3(sin(ht * 3.1 + float(h["fase"]) * 6.0), 0.0, 0.0) * 0.015 * vida
		var lado := lerpf(0.045, 0.12, sqrt(vida))
		_mm_humo.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * lado), p))
		_mm_humo.set_instance_custom_data(i, Color(vida, float(h["fase"]), 0.0, 0.0))

func _soltar_humo() -> void:
	var mejor := 0
	var viejo := -1.0
	for k in HUMOS:
		var ht: float = _humos[k]["t"]
		if ht < 0.0:
			mejor = k
			break
		if ht > viejo:
			viejo = ht
			mejor = k
	var nuevo := _humos[mejor]
	nuevo["t"] = 0.0
	nuevo["pos"] = Vector3(0.0, Y_PLATO + 0.004 + _alto_visto + 0.01, 0.0)
	nuevo["deriva"] = Vector3(_azar.randf_range(-0.05, 0.05), 0.0, 0.0)
	nuevo["fase"] = _azar.randf()

# ------------------------------------------------------------------- el montaje

## Un solo sombreador para todo lo sólido; cada material, su color de brillo.
var _sh_solido: Shader = null

func _solido(color_brillo: Color) -> ShaderMaterial:
	if _sh_solido == null:
		_sh_solido = Shader.new()
		_sh_solido.code = SOLIDO
	var m := ShaderMaterial.new()
	m.shader = _sh_solido
	m.set_shader_parameter("brillo", color_brillo)
	return m

## Se monta en el mundo (así la carga por partes de la escena lo encuentra, lo
## esconde y compila sus materiales) y luego se muda a la cámara (`anclar`).
func _repetir(malla: Mesh, material: Material, cuantas: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	# Con Compatibility, un MultiMesh SIN colores de instancia deja COLOR a cero en
	# el sombreador (el atributo apagado vale 0): el hierro y la cera salían negros.
	# Con colores, blancos, COLOR es el color de vértice tal cual.
	mm.use_colors = true
	mm.mesh = malla
	mm.instance_count = cuantas
	for i in cuantas:
		mm.set_instance_custom_data(i, Color(1.0, 1.0, 1.0, 0.0))
		mm.set_instance_color(i, Color.WHITE)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = material
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.layers = Nucleo.CAPA_SIN_REFLEJO
	mmi.extra_cull_margin = 1.0
	_mundo.add_child(mmi)
	_mios.append(mmi)
	return mm

func _montar_solidos() -> void:
	_campanilla_vista = campanilla
	_mat_hierro = _solido(Color(1.0, 0.55, 0.2))
	_mat_cera = _solido(Color(1.0, 0.62, 0.30))
	_mat_esquila = _solido(Color(1.0, 0.66, 0.22))
	_mm_hierro = _repetir(_malla_hierro(), _mat_hierro, 1)
	_mm_hierro.set_instance_transform(0, Transform3D.IDENTITY)
	_mm_cera = _repetir(_malla_cera(), _mat_cera, CERA_N)
	_mm_esquila = _repetir(_malla_esquila(), _mat_esquila, 1)
	_mmi_esquila = _mios[_mios.size() - 1] as MultiMeshInstance3D
	_campanilla_vista = campanilla
	_mm_esquila.visible_instance_count = -1 if campanilla else 0

## La campanilla se enseña o se esconde entera (la esquila, la horca y lo que
## cuelga de ella) cuando cambia `campanilla`. Las chispas que estén en el aire
## se apagan.
func _poner_campanilla() -> void:
	if campanilla == _campanilla_vista:
		return
	_campanilla_vista = campanilla
	_mm_esquila.visible_instance_count = -1 if campanilla else 0
	_mm_hierro.mesh = _malla_hierro()
	if not campanilla:
		for c in _chispas:
			c["t"] = -1.0
		if _jiron_t >= 0.0 and not _jiron_de_campana:
			_jiron_t = -1.0

## Si la campanilla está a la vista: puesta, el candelero visible y colgado de
## una cámara.
func esquila_a_la_vista() -> bool:
	return _campanilla_vista and _anclado() and _mmi_esquila != null \
		and _mmi_esquila.visible and _mm_esquila.visible_instance_count != 0

## La llama del atrezzo, de pie con la vertical del candelero.
func _llama_derecha() -> Shader:
	var sh := Shader.new()
	var codigo := LLAMA_ORIGEN.code
	if codigo.find(LLAMA_LADO_MUNDO) < 0:
		push_warning("candelero: la llama del atrezzo ha cambiado; la del candelero puede salir torcida")
	sh.code = codigo.replace(LLAMA_LADO_MUNDO, LLAMA_LADO_PROPIO)
	return sh

func _montar_llamas() -> void:
	var malla := _malla_llama()
	var sh := _llama_derecha()
	_mat_llama = ShaderMaterial.new()
	_mat_llama.shader = sh
	_mat_llama.set_shader_parameter("tex_ruido", RUIDO)
	_mat_llama.set_shader_parameter("color_borde", Paleta.ROJO_LUZ.lerp(Paleta.ROJO, 0.5))
	_mat_llama.set_shader_parameter("color_cuerpo", Paleta.NARANJA)
	_mat_llama.set_shader_parameter("color_corazon", Paleta.ORO.lerp(Paleta.NARANJA, 0.25))
	_mat_llama.set_shader_parameter("color_nucleo", Paleta.ORO_CLARO.lerp(Paleta.TIERRA_6, 0.45))
	_mat_llama.set_shader_parameter("energia", ENERGIA_LLAMA)
	_mat_llama.set_shader_parameter("prisa", 1.2)
	_mat_llama.set_shader_parameter("acorta_arriba", 1.0)
	_mm_llamas = _repetir(malla, _mat_llama, LLAMAS_N)
	# Las ánimas: la misma llama, fría y despacio. Mismo sombreador: un programa.
	_mat_anima = ShaderMaterial.new()
	_mat_anima.shader = sh
	_mat_anima.set_shader_parameter("tex_ruido", RUIDO)
	_mat_anima.set_shader_parameter("color_borde", Color(0.05, 0.35, 0.22))
	_mat_anima.set_shader_parameter("color_cuerpo", Color(0.25, 0.85, 0.50))
	_mat_anima.set_shader_parameter("color_corazon", Color(0.55, 1.0, 0.72))
	_mat_anima.set_shader_parameter("color_nucleo", Color(0.85, 1.0, 0.90))
	_mat_anima.set_shader_parameter("energia", ENERGIA_ANIMA)
	_mat_anima.set_shader_parameter("prisa", 0.7)
	_mat_anima.set_shader_parameter("acorta_arriba", 1.0)
	_mm_animas = _repetir(malla, _mat_anima, 6)
	for mm: MultiMesh in [_mm_llamas, _mm_animas]:
		for i in mm.instance_count:
			mm.set_instance_custom_data(i, Color(_azar.randf() * 10.0, 0.0, 1.0, 0.0))

## La llama guardada: la malla y el sombreador de las demás, en pálido y con el tiempo parado
## (`prisa` 0). Nace con la noche ya empezada: se cuelga ella de la cámara y se esconde si el
## candelero lo está.
func _montar_quieta() -> void:
	_mat_quieta = _mat_llama.duplicate() as ShaderMaterial
	_mat_quieta.set_shader_parameter("color_borde", Color(0.12, 0.14, 0.19))
	_mat_quieta.set_shader_parameter("color_cuerpo", Color(0.34, 0.40, 0.52))
	_mat_quieta.set_shader_parameter("color_corazon", Color(0.56, 0.64, 0.78))
	_mat_quieta.set_shader_parameter("color_nucleo", Color(0.70, 0.78, 0.90))
	_mat_quieta.set_shader_parameter("prisa", 0.0)
	_mm_quieta = _repetir(_mm_llamas.mesh, _mat_quieta, 1)
	var gi: GeometryInstance3D = _mios.back()
	gi.name = "LlamaGuardada"
	gi.visible = _mios[0].visible
	if _anclado():
		gi.get_parent().remove_child(gi)
		_cam.add_child(gi)
		gi.transform = _xf[0]

func _montar_humo() -> void:
	var sh := Shader.new()
	sh.code = HUMO
	_mat_humo = ShaderMaterial.new()
	_mat_humo.shader = sh
	_mat_humo.set_shader_parameter("tex_ruido", RUIDO)
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	_mm_humo = _repetir(q, _mat_humo, HUMOS)
	for i in _mm_humo.instance_count:
		_mm_humo.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3.ZERO))
		_mm_humo.set_instance_custom_data(i, Color(1.0, 0.0, 0.0, 0.0))

## El jirón de los efectos, que aquí se dibuja ENCIMA de todo: acaba detrás de la
## llama y lo de en medio (el suelo, un pilar) no lo puede tapar.
func _montar_jiron() -> void:
	_jiron_malla = ImmediateMesh.new()
	var sh := Shader.new()
	var codigo := JIRON_ORIGEN.code
	var i := codigo.find("render_mode ")
	if i >= 0:
		codigo = codigo.insert(i + "render_mode ".length(), "depth_test_disabled, ")
	else:
		push_warning("candelero: el jirón de los efectos ha cambiado; puede quedar tapado")
	sh.code = codigo
	_mat_jiron = ShaderMaterial.new()
	_mat_jiron.shader = sh
	_mat_jiron.set_shader_parameter("tex_manchas", RUIDO)
	_mat_jiron.set_shader_parameter("energia", 2.4)
	_mi_jiron = MeshInstance3D.new()
	_mi_jiron.mesh = _jiron_malla
	_mi_jiron.material_override = _mat_jiron
	_mi_jiron.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mi_jiron.layers = Nucleo.CAPA_SIN_REFLEJO
	_mi_jiron.extra_cull_margin = 16.0
	_mundo.add_child(_mi_jiron)
	_mios.append(_mi_jiron)

# ------------------------------------------------------------- las mallas

## La lámina de la llama del atrezzo (la gira hacia la cámara el sombreador).
func _malla_llama() -> ArrayMesh:
	var v := PackedVector3Array([Vector3(-0.5, 0.0, 0.0), Vector3(0.5, 0.0, 0.0),
		Vector3(0.5, 1.0, 0.0), Vector3(-0.5, 1.0, 0.0)])
	var uv := PackedVector2Array([Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0)])
	var nn := PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_NORMAL] = nn
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

## El color horneado: el de base (sRGB) con la luz que le llega a esa normal, en
## lineal. `a` dice cuánto le alcanza el brillo de la instancia.
static func _horneado(base: Color, n: Vector3, a: float = 0.0) -> Color:
	var l := LUZ_HORNEADA.normalized()
	var d := maxf(n.normalized().dot(l), 0.0)
	var cielo := 0.5 + 0.5 * n.normalized().y
	var k := 0.38 + 0.62 * d + 0.12 * cielo
	var c := Color(base.r * k, base.g * k, base.b * k).srgb_to_linear()
	c.a = a
	return c

## UN TORNO: revoluciona un perfil (x radio, y altura, z cuánto de la base) en
## torno al eje Y, con centro `c`. `a` es lo que deja pasar del brillo.
func _torno(st: SurfaceTool, c: Vector3, perfil: Array[Vector3], lados: int,
		base: Color, filo: Color, a: float = 0.0) -> void:
	for i in perfil.size() - 1:
		var p0 := perfil[i]
		var p1 := perfil[i + 1]
		var n2 := Vector2(p1.y - p0.y, -(p1.x - p0.x)).normalized()
		for j in lados:
			var a0 := TAU * float(j) / float(lados)
			var a1 := TAU * float(j + 1) / float(lados)
			var d0 := Vector3(cos(a0), 0.0, sin(a0))
			var d1 := Vector3(cos(a1), 0.0, sin(a1))
			var n0 := (d0 * n2.x + Vector3.UP * n2.y)
			var n1 := (d1 * n2.x + Vector3.UP * n2.y)
			var q00 := c + d0 * p0.x + Vector3.UP * p0.y
			var q01 := c + d1 * p0.x + Vector3.UP * p0.y
			var q10 := c + d0 * p1.x + Vector3.UP * p1.y
			var q11 := c + d1 * p1.x + Vector3.UP * p1.y
			var b0 := base.lerp(filo, clampf(p0.z - 1.0, 0.0, 1.0)) if p0.z > 1.0 else base * p0.z
			var b1 := base.lerp(filo, clampf(p1.z - 1.0, 0.0, 1.0)) if p1.z > 1.0 else base * p1.z
			b0.a = 1.0
			b1.a = 1.0
			_vertice(st, q00, n0, _horneado(b0, n0, a))
			_vertice(st, q10, n0, _horneado(b1, n0, a))
			_vertice(st, q11, n1, _horneado(b1, n1, a))
			_vertice(st, q00, n0, _horneado(b0, n0, a))
			_vertice(st, q11, n1, _horneado(b1, n1, a))
			_vertice(st, q01, n1, _horneado(b0, n1, a))

## UN TUBO de `desde` a `hasta`, de radio `r`.
func _tubo(st: SurfaceTool, desde: Vector3, hasta: Vector3, r: float, lados: int, base: Color) -> void:
	var eje := (hasta - desde).normalized()
	var u := eje.cross(Vector3.UP)
	if u.length_squared() < 1.0e-6:
		u = eje.cross(Vector3.RIGHT)
	u = u.normalized()
	var v := eje.cross(u).normalized()
	for j in lados:
		var a0 := TAU * float(j) / float(lados)
		var a1 := TAU * float(j + 1) / float(lados)
		var n0 := u * cos(a0) + v * sin(a0)
		var n1 := u * cos(a1) + v * sin(a1)
		var c0 := _horneado(base, n0)
		var c1 := _horneado(base, n1)
		_vertice(st, desde + n0 * r, n0, c0)
		_vertice(st, hasta + n0 * r, n0, c0)
		_vertice(st, hasta + n1 * r, n1, c1)
		_vertice(st, desde + n0 * r, n0, c0)
		_vertice(st, hasta + n1 * r, n1, c1)
		_vertice(st, desde + n1 * r, n1, c1)

## UNA CAJA (sus seis caras), de centro `c` y medio lado `m`.
func _caja(st: SurfaceTool, c: Vector3, m: Vector3, base: Color) -> void:
	var caras: Array[Vector3] = [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN,
		Vector3.BACK, Vector3.FORWARD]
	for n in caras:
		var a := Vector3(n.y, n.z, n.x)
		var b := n.cross(a)
		var centro := c + n * m.abs()
		var ea := a * m.abs()
		var eb := b * m.abs()
		var col := _horneado(base, n)
		var p0 := centro - ea - eb
		var p1 := centro + ea - eb
		var p2 := centro + ea + eb
		var p3 := centro - ea + eb
		_vertice(st, p0, n, col)
		_vertice(st, p1, n, col)
		_vertice(st, p2, n, col)
		_vertice(st, p0, n, col)
		_vertice(st, p2, n, col)
		_vertice(st, p3, n, col)

func _vertice(st: SurfaceTool, p: Vector3, n: Vector3, c: Color) -> void:
	st.set_color(c)
	st.set_normal(n)
	st.add_vertex(p)

## EL HIERRO: pie, astil con su nudo, travesaño bajo con las seis copas de
## bronce, plato del cirio, repisa de las velitas a la izquierda y horca de la
## esquila a la derecha. Una malla.
func _malla_hierro() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := C_HIERRO
	var f := C_HIERRO_FILO
	# El pie: un disco escalonado con el canto biselado (z > 1: hacia el filo).
	var pie: Array[Vector3] = [Vector3(0.0, 0.0, 0.6), Vector3(R_PIE, 0.0, 0.6),
		Vector3(R_PIE + 0.004, 0.010, 1.8), Vector3(R_PIE - 0.010, 0.018, 1.4), Vector3(0.040, 0.024, 1.0),
		Vector3(0.022, 0.030, 1.6), Vector3(0.014, Y_PIE + 0.004, 1.0)]
	_torno(st, Vector3.ZERO, pie, 16, h, f)
	# El astil y su nudo.
	_tubo(st, Vector3(0.0, Y_PIE - 0.004, 0.0), Vector3(0.0, Y_PLATO, 0.0), R_ASTIL, 8, h)
	var nudo: Array[Vector3] = [Vector3(R_ASTIL, -0.014, 1.0), Vector3(0.020, -0.007, 1.5),
		Vector3(0.024, 0.0, 2.0), Vector3(0.020, 0.007, 1.5), Vector3(R_ASTIL, 0.014, 1.0)]
	_torno(st, Vector3(0.0, 0.145, 0.0), nudo, 10, h, f)
	# El travesaño de las ánimas, con bolas en las puntas.
	var xa := X_ANIMAS[X_ANIMAS.size() - 1] + PUNTA_TRAVESANO
	_tubo(st, Vector3(-xa, Y_ANIMAS, 0.0), Vector3(xa, Y_ANIMAS, 0.0), 0.008, 6, h)
	for lado: float in [-1.0, 1.0]:
		var bola: Array[Vector3] = [Vector3(0.0, -0.012, 1.0), Vector3(0.009, -0.009, 1.3),
			Vector3(0.012, 0.0, 2.0), Vector3(0.009, 0.009, 1.3), Vector3(0.0, 0.012, 1.0)]
		_torno(st, Vector3(lado * (xa + 0.006), Y_ANIMAS, 0.0), bola, 8, h, f)
	# Las seis copas, de bronce y con el labio claro: vacías también se cuentan.
	for x in X_ANIMAS:
		var copa: Array[Vector3] = [Vector3(0.0, -0.004, 1.0), Vector3(0.008, -0.004, 1.0),
			Vector3(R_COPA * 0.85, ALTO_COPA * 0.55, 1.3), Vector3(R_COPA, ALTO_COPA, 2.0),
			Vector3(R_COPA * 0.8, ALTO_COPA, 0.35), Vector3(R_COPA * 0.5, ALTO_COPA * 0.45, 0.25),
			Vector3(0.0, ALTO_COPA * 0.4, 0.25)]
		_torno(st, Vector3(x, Y_ANIMAS + 0.004, 0.0), copa, 12, C_BRONCE * 0.8, C_BRONCE.lightened(0.3))
	# El plato del cirio.
	var plato: Array[Vector3] = [Vector3(R_ASTIL, -0.022, 1.0), Vector3(0.030, -0.010, 1.4),
		Vector3(R_PLATO - 0.005, -0.002, 1.2), Vector3(R_PLATO, 0.010, 2.0), Vector3(R_PLATO - 0.007, 0.012, 1.6),
		Vector3(0.042, 0.004, 0.7), Vector3(0.0, 0.004, 0.6)]
	_torno(st, Vector3(0.0, Y_PLATO, 0.0), plato, 16, h, f)
	# La repisa de las velitas, con su brazo al astil.
	_tubo(st, Vector3(0.0, Y_PLATO - 0.035, 0.0), Vector3(ESTANTE_X1 + 0.01, ESTANTE_Y - 0.010, 0.0), 0.006, 6, h)
	var cx := (ESTANTE_X0 + ESTANTE_X1) * 0.5
	var mx := (ESTANTE_X1 - ESTANTE_X0) * 0.5 + 0.012
	_caja(st, Vector3(cx, ESTANTE_Y - 0.004, 0.0), Vector3(mx, 0.007, 0.024), h)
	_caja(st, Vector3(cx, ESTANTE_Y - 0.002, 0.024), Vector3(mx + 0.002, 0.009, 0.003), f)
	# La horca de la esquila: sale del plato, sube y cuelga. Solo con la
	# campanilla puesta (`[sala] campanilla`): sin ella no cuelga nada.
	if _campanilla_vista:
		_tubo(st, Vector3(0.03, Y_PLATO - 0.012, 0.0), Vector3(X_HORCA, Y_PLATO - 0.012, 0.0), 0.006, 6, h)
		_tubo(st, Vector3(X_HORCA, Y_PLATO - 0.018, 0.0), Vector3(X_HORCA, Y_HORCA, 0.0), 0.006, 6, h)
		_tubo(st, Vector3(X_HORCA + 0.004, Y_HORCA, 0.0), Vector3(ESQUILA_EJE.x - 0.006, Y_HORCA, 0.0), 0.0055, 6, h)
		_tubo(st, Vector3(ESQUILA_EJE.x, Y_HORCA, 0.0), ESQUILA_EJE + Vector3(0.0, 0.002, 0.0), 0.0035, 5, f)
		var remate: Array[Vector3] = [Vector3(0.0, -0.010, 1.0), Vector3(0.010, 0.0, 2.0), Vector3(0.0, 0.010, 1.0)]
		_torno(st, Vector3(X_HORCA, Y_HORCA + 0.004, 0.0), remate, 8, h, f)
	return st.commit()

## LA CERA: un cilindro de radio 1 y alto 1 con la boca hundida y el labio
## alto; cada cirio, velita y gota es una instancia escalada. El brillo (a) solo
## en la mitad de arriba: es la cera que la llama calienta.
func _malla_cera() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c := C_CERA
	var perfil: Array[Vector3] = [Vector3(0.0, 0.0, 0.8), Vector3(1.0, 0.0, 0.9),
		Vector3(1.04, 0.35, 1.0), Vector3(0.98, 0.75, 1.0), Vector3(1.0, 0.97, 1.05),
		Vector3(0.88, 1.0, 1.1), Vector3(0.55, 0.96, 0.95), Vector3(0.0, 0.94, 0.9)]
	for i in perfil.size() - 1:
		var p0 := perfil[i]
		var p1 := perfil[i + 1]
		var n2 := Vector2(p1.y - p0.y, -(p1.x - p0.x)).normalized()
		for j in 12:
			var a0 := TAU * float(j) / 12.0
			var a1 := TAU * float(j + 1) / 12.0
			var d0 := Vector3(cos(a0), 0.0, sin(a0))
			var d1 := Vector3(cos(a1), 0.0, sin(a1))
			var n0 := d0 * n2.x + Vector3.UP * n2.y
			var n1 := d1 * n2.x + Vector3.UP * n2.y
			# Los chorretones: tres franjas algo más claras que bajan.
			var ch0 := 1.0 + 0.08 * maxf(sin(a0 * 3.0 + 0.6), 0.0)
			var ch1 := 1.0 + 0.08 * maxf(sin(a1 * 3.0 + 0.6), 0.0)
			var q := [d0 * p0.x + Vector3.UP * p0.y, d0 * p1.x + Vector3.UP * p1.y,
				d1 * p1.x + Vector3.UP * p1.y, d1 * p0.x + Vector3.UP * p0.y]
			var k := [p0.z * ch0, p1.z * ch0, p1.z * ch1, p0.z * ch1]
			var nn := [n0, n0, n1, n1]
			var aa := [smoothstep(0.4, 1.0, p0.y), smoothstep(0.4, 1.0, p1.y),
				smoothstep(0.4, 1.0, p1.y), smoothstep(0.4, 1.0, p0.y)]
			for idx: int in [0, 1, 2, 0, 2, 3]:
				var kk: float = k[idx]
				var col := Color(minf(c.r * kk, 1.0), minf(c.g * kk, 1.0), minf(c.b * kk, 1.0))
				_vertice(st, q[idx], nn[idx], _horneado(col, nn[idx], aa[idx]))
	return st.commit()

## LA ESQUILA: una campanita de bronce colgada de su asa, con el badajo. El eje
## (0, 0, 0) es el gancho: cuelga hacia −Y.
func _malla_esquila() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var b := C_BRONCE
	var filo := C_BRONCE.lightened(0.35)
	# El asa: dos tubos.
	_tubo(st, Vector3(-0.006, -0.002, 0.0), Vector3(0.0, 0.004, 0.0), 0.0028, 5, b)
	_tubo(st, Vector3(0.006, -0.002, 0.0), Vector3(0.0, 0.004, 0.0), 0.0028, 5, b)
	# La campana, de la corona al labio (a: el brillo la alcanza toda).
	var perfil: Array[Vector3] = [Vector3(0.0, -0.004, 1.2), Vector3(0.011, -0.005, 1.4),
		Vector3(0.016, -0.012, 1.2), Vector3(0.018, -0.026, 1.0), Vector3(0.022, -0.042, 1.0),
		Vector3(0.030, -0.054, 1.4), Vector3(0.035, -0.060, 2.0), Vector3(0.032, -0.062, 1.6),
		Vector3(0.026, -0.056, 0.4), Vector3(0.016, -0.030, 0.3), Vector3(0.0, -0.012, 0.3)]
	# Los perfiles de la campana bajan: se dan la vuelta para que la normal mire
	# afuera (si no, la luz horneada la deja negra).
	perfil.reverse()
	_torno(st, Vector3.ZERO, perfil, 14, b, filo, 0.9)
	# El badajo, asomando por la boca.
	var badajo: Array[Vector3] = [Vector3(0.0, -0.050, 1.0), Vector3(0.006, -0.056, 1.5),
		Vector3(0.0075, -0.062, 2.0), Vector3(0.006, -0.068, 1.5), Vector3(0.0, -0.072, 1.0)]
	badajo.reverse()
	_torno(st, Vector3.ZERO, badajo, 8, C_HIERRO, C_HIERRO_FILO, 0.3)
	return st.commit()
