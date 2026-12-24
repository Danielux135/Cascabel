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
## lógica aparte: no ve ningún nodo). Sin letras, salvo las de los puntos 6 y 9. Un color por
## mejora (los de `mejoras_noche.gd::COLORES`), ninguno dorado, para que no se confunda
## con las bocas que arden en ascua cuando la campana está armada (y con forma de ARO,
## no de flecha).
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
##      el sitio de cada lápida caída, mientras la fila está a medias. Con las tres
##      caídas ninguna: la fila ya está hecha y la mesa la va a levantar.
##   5. EL GOTERÓN (con la de la vela): cuando una fila da sus segundos, una gota
##      de luz lila sube por el cirio, del plato a la punta, en `GOTERON_S`.
##   6. EL LETRERO, con `[mejoras] letrero = 2`: mientras hay oferta, junto a cada
##      sitio encendido, tumbada en el suelo, la frase de lo que hace su mejora
##      (`frase_de`) en su color. Se va al cerrarse la oferta. Con 0 o 1 no se crea. Los tres
##      se hacen escondidos en cuanto hay mejoras (ya en la portada): hacerlos al abrirse la
##      primera oferta caía dentro de la campanada, con la bola en juego.
##      Con `[ayuda] mas_claro`, dos de los tres van en otro sitio, sin amontonarse.
##   7. LO DE LAS CUATRO QUE SE AÑADEN (`cuenco`, `fuelle`, `tres_golpes`): va aparte, en
##      `mejoras_nuevas.gd`, que no se crea si esta noche no puede salir ninguna de ellas. Lo
##      del `pabilo` (la llama quieta) es del candelero.
##   8. LAS FILAS QUE DAN VELA, con `[ayuda] mas_claro`: al coger la VELA, un charco lila al pie de
##      cada una de las seis dianas de abajo (las LÁPIDAS y los ESCUDOS), `FILAS_VELA_S`. Con otra
##      oferta abierta espera a que se cierre: parecerían un sitio más. Sin la línea no se crean.
##   9. LA LETRA DE CADA FICHA, con `[ayuda] mas_claro`: la primera de su mejora, encima de la luz.
##
## LA FICHA LATE UN MOMENTO CUANDO SU MEJORA ACTÚA (la señal `mejora_actua`): crece y se
## enciende durante `PULSO_S`. Las cuatro que se añaden, siempre; las tres de antes, solo con
## `se_nota`. La del pabilo se queda grande mientras guarda. Con la vela ya apagada, ninguna; y la
## de la vela tampoco si lo que ha dado la fila «no cabe».
##
## CON `[mejoras] se_nota = true`: la gota sube más grande cuantos más segundos han
## entrado de verdad (`ultima_vela_s`); si lo que ha entrado no llega a contar
## (`MejorasNoche.no_cabe`, el mismo corte que lo que se lee y lo que suena) no sube: asoma
## arriba y se derrama por fuera del cirio. Y los braseros se encienden de golpe
## desde el segundo seguido, con un charco más ancho.
##
## EN LA PAUSA nada de esto late ni se mueve (`mundo_noche.gd::en_pausa`).
##
## LO QUE SE LE PREGUNTA (para las sondas): `creados()`, `contar()`,
## `sitios_vistos()`, `fichas_vistas()`, `huecos_vistos()`, `braseros_vistos()`,
## `racha_vista()`, `goteron()`, `letreros_vistos()`, `letreros_creados()`,
## `filas_vela_vistas()`, `letras_vistas()`.

const Nucleo := preload("res://cripta3d/mundo_cripta.gd")
const MejorasNoche := preload("res://cripta3d/una_noche/mejoras_noche.gd")
const MejorasNuevas := preload("res://cripta3d/una_noche/mundo/mejoras_nuevas.gd")

## ---- LOS NÚMEROS DE FORMA (se preguntarán) ----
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
## Con `se_nota`, y las de las cuatro que se añaden siempre: con 1,8 el centro sale blanco y de
## cerca no se distinguen por el color.
const FUERZA_FICHA_NUEVA := 0.9
## Las tres de antes: su ficha late solo con `se_nota`.
const LAS_DE_ANTES: Array[String] = ["braseros", "vela", "lapidas"]
## El latido de una ficha cuando su mejora actúa: lo que dura, cuánto crece y cuánto luce de más.
const PULSO_S := 0.55
## En qué parte del latido está en lo alto.
const PULSO_ALTO := 0.15
const PULSO_CRECE := 0.5
const PULSO_LUCE := 1.4
## La del pabilo mientras guarda: a qué parte del latido se queda.
const PULSO_GUARDA := 0.45
## El goterón: lo que tarda en subir, lo que tarda en apagarse arriba, su tamaño
## (ancho, alto) en unidades del candelero, y a qué distancia del eje del cirio va.
const GOTERON_S := 1.2
const GOTERON_FIN_S := 0.4
const GOTERON_TAM := Vector2(0.036, 0.054)
const GOTERON_Z := 0.05
const FUERZA_GOTERON := 1.0
## CON `se_nota`. La gota: cuántas veces el tamaño de siempre con 0 y con
## `GOTA_LLENA_S` segundos o más, y lo que tarda
## la que no cabe en caer por fuera, y su tamaño.
const GOTA_TAM := Vector2(0.8, 2.2)
const GOTA_LLENA_S := 12.0
const NO_CABE_S := 1.3
const NO_CABE_TAM := 1.1
## Los braseros: cuánto de encendida está ya el ascua con dos seguidos (0 a 1; con diez,
## 1), lo que luce el charco con dos y con diez, y por cuánto se multiplica su radio. Con
## más luz con dos, el charco salía blanco ya de entrada y no quedaba a dónde subir.
const NOTA_CON_DOS := 0.3
const NOTA_FUERZA := Vector2(2.6, 5.5)
const NOTA_RADIO := 1.35
## EL LETRERO del suelo. Dónde va cada uno (px de mesa): el centro, y lo que cabe de
## ancho y de alto. A mano, mirando la toma de jugar: el del CORO a la izquierda de su
## aro, el de la CATACUMBA debajo del suyo, el de las LÁPIDAS delante de ellas. No
## pisan ningún aro, ni la rosa, ni el disco, ni las flechas, ni las palas.
const LETRERO_SITIO := {
	"coro": Rect2(142.0, 915.0, 66.0, 60.0),
	"catacumba": Rect2(257.0, 1032.0, 60.0, 52.0),
	"lapidas": Rect2(136.0, 864.0, 84.0, 46.0),
}
## Lo mismo con `[ayuda] mas_claro`: la del CORO, más abajo y junto a su aro, y la de las LÁPIDAS, pegada
## a ellas. Con los de arriba, esas dos se leían como una sola. (A la derecha del aro del CORO, el
## raíl tapaba la primera letra de cada renglón.)
const LETRERO_SITIO_CLARO := {
	"coro": Rect2(156.0, 925.0, 66.0, 45.0),
	"catacumba": Rect2(257.0, 1032.0, 60.0, 52.0),
	"lapidas": Rect2(119.0, 852.0, 88.0, 44.0),
}
## Los renglones que puede llevar como mucho: se queda con los que dan la letra más grande.
const LETRERO_LINEAS := 3
## Lo más alta que puede ser una mayúscula (px de mesa) y lo que se estiran las letras
## hacia el fondo, para que vistas desde la cámara (que las aplasta) salgan derechas.
const LETRERO_ALTO := 14.0
const LETRERO_ESTIRA := 2.1
const LETRERO_LETRA := ["Bahnschrift SemiCondensed", "Bahnschrift", "Arial Narrow", "Arial"]
const LETRERO_CUERPO := 64
const LETRERO_BORDE := 14
## Lo que se juntan los renglones (en fracción del cuerpo): todo va en mayúsculas.
const LETRERO_JUNTA := 0.12
## Cuánto se aclara el color para leerlo (0 el suyo, 1 blanco) y cuánto luce.
const LETRERO_CLARO := 0.10
const LETRERO_FUERZA := 0.85
const LETRERO_ALTURA := 0.016
## LAS FILAS QUE DAN VELA (`mas_claro`): lo que lucen al coger la VELA (s), desde cuándo se van
## apagando, y lo que se apartan de la pared las de los ESCUDOS, que están pegados a ella (px de mesa).
const FILAS_VELA_S := 6.0
const FILAS_APAGA_S := 5.0
const FILAS_ESCUDO := 10.0
## LA LETRA DE LA FICHA (`mas_claro`): su cuerpo, lo que mide cada punto y su color.
const LETRA_FICHA_CUERPO := 64
const LETRA_FICHA_PUNTO := 0.00054
const LETRA_FICHA_COLOR := Color(0.03, 0.02, 0.02)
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
## Los segundos que enseña la gota (< 0: la de siempre) y si es la que no cabe.
var _got_s := -1.0
var _no_cabe := false
## sitio → su letrero; vacío mientras no haga falta ninguno.
var _letreros: Dictionary = {}
## sitio → la frase que lleva puesta (sin partir), con «|claro» detrás si va en los sitios de `mas_claro`.
var _frases: Dictionary = {}
var _letra: Font = null
## La mejora a cuya señal se está atento (la de la fila que da vela).
var _oye: Object = null
## mejora → s desde que su ficha empezó a latir; sin entrada, no late.
var _pulsos: Dictionary = {}
## Los charcos de las filas que dan vela (vacío sin `mas_claro`), s que llevan luciendo (< 0, no
## lucen) y si en el cuadro de antes ya se llevaba la VELA.
var _filas_vela: Array[MeshInstance3D] = []
var _filas_t := -1.0
var _tenia_vela := false
## La letra de cada ficha, en el orden de `_fichas` (vacío sin `mas_claro`).
var _letras_ficha: Array[Label3D] = []
## Lo que se ve de las cuatro que se añaden (`mejoras_nuevas.gd`); null hasta que hace falta.
var _nuevas: MejorasNuevas = null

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
	_oir(m)
	# En la pausa se dibuja lo mismo, quieto.
	if _mundo.has_method("en_pausa") and bool(_mundo.call("en_pausa")):
		delta = 0.0
	_t += delta
	_poner_sitios(m)
	_poner_letreros(m)
	_poner_huecos(m)
	_poner_filas_vela(m, delta)
	_poner_braseros(m)
	_correr_pulsos(delta)
	_poner_fichas(m)
	_poner_goteron(m, delta)
	_poner_nuevas(m, delta)

## El estado de las mejoras, o null (apagadas, sin noche o sin mundo).
func _estado() -> Object:
	if _mundo == null or _mundo.get("noche") == null:
		return null
	return _mundo.noche.get("mejoras")

func _se_nota() -> bool:
	return _mundo.has_method("interruptor") and bool(_mundo.call("interruptor", "mejoras", "se_nota", false))

func _mas_claro() -> bool:
	return _mundo.has_method("interruptor") and bool(_mundo.call("interruptor", "ayuda", "mas_claro", false))

## Se apunta (una vez) a la señal de las filas que dan vela: la que no da NADA no cuenta
## en `velas_dadas`, y solo se sabe por ahí.
func _oir(m: Object) -> void:
	if m == _oye:
		return
	if is_instance_valid(_oye) and _oye.is_connected("vela_de_fila_dada", _al_dar_vela):
		_oye.disconnect("vela_de_fila_dada", _al_dar_vela)
	if is_instance_valid(_oye) and _oye.is_connected("mejora_actua", _al_actuar):
		_oye.disconnect("mejora_actua", _al_actuar)
	_oye = m
	_pulsos.clear()
	if m.has_signal("mejora_actua") and not m.is_connected("mejora_actua", _al_actuar):
		m.connect("mejora_actua", _al_actuar)
	if m.has_signal("vela_de_fila_dada") and not m.is_connected("vela_de_fila_dada", _al_dar_vela):
		m.connect("vela_de_fila_dada", _al_dar_vela)

func _al_dar_vela(entraron: float, valia: float) -> void:
	if MejorasNoche.no_cabe(entraron, valia) and not _escondido and _se_nota():
		_got_t = 0.0
		_no_cabe = true

## Una mejora acaba de hacer lo suyo: su ficha late, y lo que se vea de ella. Con la vela ya
## apagada, nada (la bola que acaba la noche gasta el cuenco, pero no hay noche que salvar).
func _al_actuar(mejora: String, _cuanto: float) -> void:
	if _escondido or noche_acabada():
		return
	# La fila que «no cabe» no ha dado nada, aunque hayan entrado unas centésimas: la ficha dice
	# lo mismo que la gota.
	if mejora == "vela" and MejorasNoche.no_cabe(float(_oye.get("ultima_vela_s")), float(_oye.get("ultima_vela_valia"))):
		return
	if not mejora in LAS_DE_ANTES or _se_nota():
		# Con el latido en marcha no se empieza de cero: si subía, sigue; si bajaba, vuelve arriba.
		_pulsos[mejora] = minf(float(_pulsos.get(mejora, 0.0)), PULSO_ALTO * PULSO_S)
	if _nuevas != null:
		_nuevas.actua(mejora)

## La vela se ha apagado.
func noche_acabada() -> bool:
	return _mundo != null and _mundo.get("noche") != null and bool(_mundo.noche.terminada)

## La noche se ha acabado o se ha dejado: las luces de las filas no siguen detrás del cartel.
func olvidar_filas() -> void:
	_filas_t = -1.0

## Empieza otra noche (o se vuelve a la portada): nada de lo que estaba a medias sigue. Lo
## llama `mundo_noche.gd::reiniciar_noche`: `actualizar` no puede verlo solo, porque en la
## pausa lo que estaba a medias se queda esperando.
func reiniciar() -> void:
	_pulsos.clear()
	_got_t = -1.0
	_no_cabe = false
	_velas_vistas = -1
	_filas_t = -1.0
	_tenia_vela = false
	if _nuevas != null:
		_nuevas.olvidar()

func _correr_pulsos(delta: float) -> void:
	for mejora: String in _pulsos.keys():
		_pulsos[mejora] = float(_pulsos[mejora]) + delta
		if float(_pulsos[mejora]) >= PULSO_S:
			_pulsos.erase(mejora)

## Cuánto late ahora la ficha de una mejora: 0 quieta, 1 en lo alto. Sube de golpe y baja.
func pulso(mejora: String) -> float:
	if not _pulsos.has(mejora):
		return 0.0
	var u := clampf(float(_pulsos[mejora]) / PULSO_S, 0.0, 1.0)
	return smoothstep(0.0, PULSO_ALTO, u) * (1.0 - smoothstep(PULSO_ALTO, 1.0, u))

func _poner_nuevas(m: Object, delta: float) -> void:
	if _nuevas == null:
		if not MejorasNuevas.hace_falta(m):
			return
		_nuevas = MejorasNuevas.new()
		_nuevas.montar(self, _mundo)
	_nuevas.actualizar(m, delta)

func _esconder() -> void:
	_escondido = true
	reiniciar()
	if _nuevas != null:
		_nuevas.soltar_estrenos()
	for l: Label3D in _letreros.values():
		if is_instance_valid(l):
			l.visible = false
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
		var color := MejorasNoche.color_de(str(encendidos.get(sitio, "")))
		for mi: MeshInstance3D in _sitios[sitio]:
			mi.visible = si
			if si:
				_pintar(mi, color, FUERZA_SITIO * late)

func _poner_huecos(m: Object) -> void:
	var si := bool(m.call("tiene", "lapidas"))
	# Con la fila entera en el suelo no queda ningún hueco que enseñar: ya está hecha, y
	# la mesa tarda medio segundo en levantarla.
	var en_pie := 0
	for c in _lapidas:
		if bool(c.activo):
			en_pie += 1
	if en_pie == 0:
		si = false
	for k in _huecos.size():
		var caida: bool = si and not bool(_lapidas[k].activo)
		_huecos[k].visible = caida
		if caida:
			_pintar(_huecos[k], MejorasNoche.color_de("lapidas"), FUERZA_HUECO)

## Las seis dianas que dan vela, al coger la VELA, y solo entonces: si en ese momento hay otra oferta
## abierta, o se abre mientras lucen, se quedan sin salir, que después parecerían de la otra mejora. En
## la pausa el reloj no corre (`delta` es 0). Con la vela apagada no lucen, ni si las filas no dan vela.
func _poner_filas_vela(m: Object, delta: float) -> void:
	var tiene := bool(m.call("tiene", "vela"))
	var se_coge := tiene and not _tenia_vela
	_tenia_vela = tiene
	var claro := _mas_claro()
	if claro and _filas_vela.is_empty():
		_crear_filas_vela()
		# Un mundo recién hecho con la VELA ya cogida (se cambian los gráficos a mitad de noche): no se
		# coge ahora.
		se_coge = false
	if se_coge and float(m.get("vela_fila")) > 0.0:
		_filas_t = 0.0
	if not claro or not tiene or noche_acabada() or not (m.get("encendidos") as Dictionary).is_empty():
		_filas_t = -1.0
	var se_ven := _filas_t >= 0.0
	if se_ven:
		_filas_t += delta
		if _filas_t >= FILAS_VELA_S:
			_filas_t = -1.0
			se_ven = false
	for mi in _filas_vela:
		mi.visible = se_ven
		if se_ven:
			_pintar(mi, MejorasNoche.color_de("vela"), FUERZA_HUECO * (1.0 - smoothstep(FILAS_APAGA_S, FILAS_VELA_S, _filas_t)))

func _crear_filas_vela() -> void:
	var mesa: Object = _mundo.get("mesa")
	if mesa == null:
		return
	for banco: int in MejorasNoche.BANCOS_VELA:
		for c in mesa.bancos[banco]:
			var mi := _luz("MejoraFilaVela%d" % _filas_vela.size(), Vector2.ONE * RADIO_LAPIDA * 2.0 * Nucleo.E, true, 0.0, _mundo)
			_en_suelo(mi, c.centro() - Vector2(FILAS_ESCUDO if banco == 1 else 0.0, 0.0))
			mi.position.y += 0.002
			_filas_vela.append(mi)

func _poner_braseros(m: Object) -> void:
	var racha := int(m.get("racha_braseros")) if bool(m.call("tiene", "braseros")) else 0
	_racha_vista = racha
	var f := clampf(float(racha) / float(RACHA_LLENA), 0.0, 1.0)
	# `se_nota`: con uno solo, lo de siempre; desde el segundo, de golpe.
	var nota := racha >= 2 and _se_nota()
	var sube := 0.0
	if nota:
		sube = clampf(float(racha - 2) / float(RACHA_LLENA - 2), 0.0, 1.0)
	for k in _brasas.size():
		_brasas[k].visible = racha > 0
		if racha <= 0:
			continue
		_brasas[k].scale = Vector3.ONE * (NOTA_RADIO if nota else 1.0)
		_pintar(_brasas[k], ROJO.lerp(BLANCO, f),
			lerpf(NOTA_FUERZA.x, NOTA_FUERZA.y, sube) if nota else FUERZA_BRASERO * lerpf(0.35, 1.0, f))
		# El ascua: `piezas.gd` la pone cada cuadro antes que esto; aquí se le suma.
		var s: Dictionary = _braseros[k]
		var ascua := s.get("ascua") as ShaderMaterial
		if ascua != null:
			var e := float(ascua.get_shader_parameter("energia"))
			ascua.set_shader_parameter("energia", e + ASCUA_MAS * (lerpf(NOTA_CON_DOS, 1.0, sube) if nota else f))

func _poner_fichas(m: Object) -> void:
	var cogidas: Array = m.get("cogidas")
	var percha := _percha()
	var compensa := float(_mundo.call("luz_compensada")) if _mundo.has_method("luz_compensada") else 1.0
	# La cuarta solo existe si se llega a llevar cuatro.
	while _fichas.size() < cogidas.size():
		var otra := _luz("MejoraFicha%d" % _fichas.size(), Vector2.ONE * FICHA_TAM, false, 0.0, _mundo)
		otra.material_override = _material(Color.WHITE, 0.0, 0.55)
		_fichas.append(otra)
	var claro := _mas_claro()
	while claro and _letras_ficha.size() < _fichas.size():
		_letras_ficha.append(_crear_letra_ficha(_letras_ficha.size()))
	for k in _fichas.size():
		var mi := _fichas[k]
		var si := k < cogidas.size() and _colgar(mi, percha)
		mi.visible = si
		if si:
			var mejora := str(cogidas[k])
			var p := pulso(mejora)
			if mejora == "pabilo" and bool(m.get("pabilo_guarda")):
				p = maxf(p, PULSO_GUARDA)
			var base := Basis.IDENTITY if p <= 0.0 else Basis.from_scale(Vector3.ONE * (1.0 + PULSO_CRECE * p))
			mi.transform = Transform3D(base, sitio_ficha(k))
			var luce := FUERZA_FICHA if mejora in LAS_DE_ANTES and not _se_nota() else FUERZA_FICHA_NUEVA
			_pintar(mi, MejorasNoche.color_de(mejora), luce * compensa * (1.0 + PULSO_LUCE * p))
			if k < _letras_ficha.size():
				_letras_ficha[k].visible = claro
				_letras_ficha[k].text = MejorasNoche.nombre_de(mejora).left(1)

## La letra de la ficha k: hija suya, así que late, se cuelga y se esconde con ella.
func _crear_letra_ficha(k: int) -> Label3D:
	var l := Label3D.new()
	l.name = "MejoraLetra%d" % k
	l.font = _la_letra()
	l.font_size = LETRA_FICHA_CUERPO
	l.pixel_size = LETRA_FICHA_PUNTO
	l.outline_size = 0
	l.modulate = LETRA_FICHA_COLOR
	l.shaded = false
	l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	l.render_priority = 1
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.layers = Nucleo.CAPA_SIN_REFLEJO
	l.position.z = 0.004
	_fichas[k].add_child(l)
	return l

## El sitio de la ficha k, en el marco del candelero.
static func sitio_ficha(k: int) -> Vector3:
	return Vector3(FICHA_X0 + FICHA_PASO * k, FICHA_Y, 0.0)

func _poner_goteron(m: Object, delta: float) -> void:
	var dadas := int(m.get("velas_dadas"))
	if _velas_vistas < 0 or dadas < _velas_vistas:
		_velas_vistas = dadas
	elif dadas > _velas_vistas:
		_velas_vistas = dadas
		_got_t = 0.0
		_no_cabe = _se_nota() and MejorasNoche.no_cabe(float(m.get("ultima_vela_s")), float(m.get("ultima_vela_valia")))
		_got_s = float(m.get("ultima_vela_s")) if _se_nota() else -1.0
	var percha := _percha()
	if _got_t < 0.0 or not _colgar(_goteron, percha):
		_goteron.visible = false
		return
	_got_t += delta
	if _got_t > (NO_CABE_S if _no_cabe else GOTERON_S + GOTERON_FIN_S):
		_got_t = -1.0
		_goteron.visible = false
		return
	var cand: Object = _mundo.get("_candelero")
	var arriba := Y_PLATO + float(cand.get("_alto_visto"))
	if _no_cabe:
		_poner_la_que_no_cabe(arriba)
		return
	var s := clampf(_got_t / GOTERON_S, 0.0, 1.0)
	var y := lerpf(Y_PLATO + 0.03, arriba - 0.01, smoothstep(0.0, 1.0, s))
	var apaga := 1.0 - clampf((_got_t - GOTERON_S) / GOTERON_FIN_S, 0.0, 1.0)
	var compensa := float(_mundo.call("luz_compensada")) if _mundo.has_method("luz_compensada") else 1.0
	_goteron.visible = true
	var tam := 1.0 if _got_s < 0.0 else lerpf(GOTA_TAM.x, GOTA_TAM.y, clampf(_got_s / GOTA_LLENA_S, 0.0, 1.0))
	_goteron.transform = Transform3D(Basis.from_scale(Vector3.ONE * tam), Vector3(0.0, y, GOTERON_Z))
	# Se pone encima de la cera (no suma): su color tal cual, y se va apagando arriba.
	_pintar(_goteron, MejorasNoche.color_de("vela"), FUERZA_GOTERON * compensa)
	_goteron.transparency = 1.0 - apaga

## La gota que no cabe (la vela estaba en su tope): asoma en lo alto del cirio, se va al
## borde y cae por fuera, del lado de las fichas, apagándose.
func _poner_la_que_no_cabe(arriba: float) -> void:
	var u := clampf(_got_t / NO_CABE_S, 0.0, 1.0)
	var borde := smoothstep(0.15, 0.45, u)
	var cae := clampf((u - 0.35) / 0.65, 0.0, 1.0)
	var y := lerpf(arriba - 0.012, Y_PLATO + 0.05, cae * cae)
	var compensa := float(_mundo.call("luz_compensada")) if _mundo.has_method("luz_compensada") else 1.0
	_goteron.visible = true
	_goteron.transform = Transform3D(Basis.from_scale(Vector3.ONE * NO_CABE_TAM * smoothstep(0.0, 0.15, u)
		+ Vector3.ONE * 0.001), Vector3(lerpf(0.0, 0.058, borde), y, GOTERON_Z))
	_pintar(_goteron, MejorasNoche.color_de("vela"), FUERZA_GOTERON * compensa)
	_goteron.transparency = smoothstep(0.65, 1.0, u)

# ------------------------------------------------------------------ el letrero

## La letra de lo que se escribe aquí.
func _la_letra() -> Font:
	if _letra == null:
		var letra := SystemFont.new()
		letra.font_names = PackedStringArray(LETRERO_LETRA)
		letra.font_weight = 700
		_letra = letra
	return _letra

func _sitio_letrero(sitio: String) -> Rect2:
	return LETRERO_SITIO_CLARO[sitio] if _mas_claro() else LETRERO_SITIO[sitio]

## En el centro de su sitio, a ras de suelo.
func _colocar_letrero(l: Label3D, sitio: Rect2) -> void:
	var c := sitio.get_center()
	l.position = Vector3(c.x * Nucleo.E, _mundo.altura_en(c) + LETRERO_ALTURA, c.y * Nucleo.E)

func _poner_letreros(m: Object) -> void:
	var si := _mundo.has_method("numero") and float(_mundo.call("numero", "mejoras", "letrero", 0.0)) >= 1.5
	var encendidos: Dictionary = m.get("encendidos")
	if _letreros.is_empty():
		if not si:
			return
		_crear_letreros()
	var compensa := float(_mundo.call("luz_compensada")) if _mundo.has_method("luz_compensada") else 1.0
	for sitio: String in _letreros:
		var l: Label3D = _letreros[sitio]
		l.visible = si and encendidos.has(sitio)
		if not l.visible:
			continue
		var mejora := str(encendidos[sitio])
		var frase := str(m.call("frase_de", mejora))
		# Con `mas_claro` cambia el sitio: hay que volver a ajustarla aunque diga lo mismo.
		var clave := frase + ("|claro" if _mas_claro() else "")
		if str(_frases.get(sitio, "")) != clave:
			_frases[sitio] = clave
			var donde := _sitio_letrero(sitio)
			_ajustar(l, frase, donde)
			_colocar_letrero(l, donde)
		var c := MejorasNoche.color_de(mejora).lerp(Color.WHITE, LETRERO_CLARO)
		var f := minf(LETRERO_FUERZA * compensa, 1.0)
		l.modulate = Color(c.r * f, c.g * f, c.b * f).linear_to_srgb()

func _crear_letreros() -> void:
	var letra := _la_letra()
	for sitio: String in LETRERO_SITIO:
		var l := Label3D.new()
		l.name = "MejoraLetrero_" + sitio
		l.font = letra
		l.font_size = LETRERO_CUERPO
		l.outline_size = LETRERO_BORDE
		l.outline_modulate = Color(0.02, 0.015, 0.012, 0.85)
		l.line_spacing = -LETRERO_JUNTA * LETRERO_CUERPO
		l.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		l.shaded = false
		l.double_sided = false
		l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.layers = Nucleo.CAPA_SIN_REFLEJO
		# Tumbado en el suelo, leyéndose desde las palas (como `rotulo.gd`).
		l.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
		_colocar_letrero(l, _sitio_letrero(sitio))
		l.visible = false
		_mundo.add_child(l)
		_letreros[sitio] = l
	# Medir unas letras las deja cargadas: la primera frase no las espera.
	_letra.get_string_size("ABCDEFGHIJLMNÑOPQRSTUVXZÁÉÍÓÚ0123456789+:,", HORIZONTAL_ALIGNMENT_LEFT, -1, LETRERO_CUERPO)

## Escribe la frase en su sitio con la letra más grande que quepa (en 1, 2 o 3 renglones).
func _ajustar(l: Label3D, frase: String, sitio: Rect2) -> void:
	var mejor := 0.0
	for cuantas in range(1, LETRERO_LINEAS + 1):
		var texto := partir(frase, cuantas)
		var lineas := texto.split("\n")
		var ancho := 1.0
		for t in lineas:
			ancho = maxf(ancho, _letra.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, LETRERO_CUERPO).x)
		var alto := (_letra.get_height(LETRERO_CUERPO) - LETRERO_JUNTA * LETRERO_CUERPO) * lineas.size()
		var px := minf(sitio.size.x / ancho, sitio.size.y / (alto * LETRERO_ESTIRA))
		px = minf(px, LETRERO_ALTO / (LETRERO_CUERPO * 0.7 * LETRERO_ESTIRA))
		if px > mejor:
			mejor = px
			l.text = texto
	l.pixel_size = mejor * Nucleo.E
	l.scale = Vector3(1.0, LETRERO_ESTIRA, 1.0)

## Reparte una frase en `lineas` renglones como mucho, sin partir palabras ni separar un
## número de lo que cuenta («+12 S», «100 MÁS»), con el más largo lo más corto posible.
static func partir(frase: String, lineas: int) -> String:
	var palabras := PackedStringArray()
	var con_numero := false
	for p in frase.split(" ", false):
		if con_numero:
			palabras[palabras.size() - 1] += " " + p
		else:
			palabras.append(p)
		con_numero = not con_numero and p.rstrip("0123456789,") != p
	if palabras.is_empty():
		return ""
	var ancho := 1
	for p in palabras:
		ancho = maxi(ancho, p.length())
	while true:
		var hechas := PackedStringArray()
		var linea := ""
		for p in palabras:
			if linea == "":
				linea = p
			elif linea.length() + 1 + p.length() <= ancho:
				linea += " " + p
			else:
				hechas.append(linea)
				linea = p
		hechas.append(linea)
		if hechas.size() <= maxi(lineas, 1):
			return "\n".join(hechas)
		ancho += 1
	return frase

# ------------------------------------------------------------------ preguntas

## Cuántos nodos hay creados (0 de serie).
func creados() -> int:
	return _mios.size()

func contar() -> Dictionary:
	var n := 0
	for gi in _mios:
		if is_instance_valid(gi) and gi.is_visible_in_tree():
			n += 1
	n += letreros_vistos().size()
	return {"mallas": n, "llamadas": n}

## Los letreros del suelo que se ven: sitio → su nodo.
func letreros_vistos() -> Dictionary:
	var d := {}
	for sitio: String in _letreros:
		if (_letreros[sitio] as Label3D).is_visible_in_tree():
			d[sitio] = _letreros[sitio]
	return d

## Cuántos letreros hay creados (0 hasta que hacen falta).
func letreros_creados() -> int:
	return _letreros.size()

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

## Las letras de las fichas que se ven, en orden.
func letras_vistas() -> Array[Label3D]:
	var a: Array[Label3D] = []
	for l in _letras_ficha:
		if l.is_visible_in_tree():
			a.append(l)
	return a

## Los charcos de las filas que dan vela que se ven.
func filas_vela_vistas() -> Array[MeshInstance3D]:
	var a: Array[MeshInstance3D] = []
	for mi in _filas_vela:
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

## Lo de las cuatro que se añaden, o null si no se ha creado.
func nuevas() -> MejorasNuevas:
	return _nuevas

## La racha que se está enseñando (0 sin la mejora de los braseros).
func racha_vista() -> int:
	return _racha_vista

## El goterón: el nodo si se ve, o null.
func goteron() -> MeshInstance3D:
	return _goteron if _goteron != null and _goteron.is_visible_in_tree() else null
