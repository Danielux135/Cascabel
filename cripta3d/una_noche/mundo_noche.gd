extends "res://cripta3d/grande/mundo_grande.gd"

## UNA NOCHE · EL MUNDO. Es el de la mesa grande (CRIPTA MAYOR) con dos cosas más:
##
##   1. EL CANDELERO (`mundo/candelero.gd`): la vela dibujada, UNO SOLO, colgado de
##      la cámara de juego, siempre abajo a la izquierda de la pantalla, derecho y
##      del mismo tamaño en la nave, en el ábside y en todas las vistas (los dos de
##      la sala, uno por planta, no se leían y ya no están). Es un módulo con el
##      contrato de siempre, pero ni `ORDEN` ni `EXTRA` lo conocen: aquí se monta
##      con su ruta entera, se avanza y se le da la calidad A MANO. Se cuelga solo
##      de la cámara en el primer cuadro en que la hay. Medido en captura a
##      1920×1080: cirio de 293 px a tope, caja en x 54–429 · y 412–975.
##   2. LA LUZ DE LA SALA según la noche, que AVISA POR GRADOS. Se lleva con la
##      EXPOSICIÓN del entorno (`entorno.tonemap_exposure`), que oscurece lo que se
##      ve sin tocar ni una luz: casi toda la luz de la sala la ponen los fuegos,
##      el ambiente solo vale 0,50 y bajarlo apenas se nota. El candelero no se
##      oscurece: su brillo se multiplica por lo contrario (`compensa`).
##      El ALBA, además, calienta: el ambiente y la niebla (de los dos entornos, el
##      de la cámara y el del reflejo, juntos) y la luna, que entra por el óculo,
##      pasan a tono de amanecer.
##
##      sin encender (desde que empieza hasta `vela_encendida`)    PENUMBRA, 0,60
##      encendida, con vela de sobra                               la de siempre, 1
##      encendida, de 2,25 × `umbral_baja` (45 s) a `umbral_baja`  baja POCO A POCO
##                 con la vela, de 1 a 0,64 (LA RAMPA)
##      encendida, por debajo de `umbral_baja` (20 s)              0,64
##      alba                                                       1,12, en 3 s, y
##                 con la vela baja, la misma rampa (de 1,12 a 0,72) sin perder el calor
##      apagada (`terminada`)                                      APAGADA, 0,36,
##                 y el candelero al `BRILLO_APAGADO` de su brillo
##
##      Medido en captura (luminancia media de la toma, la bola en el saque):
##      penumbra 15,8, encendida 24,1 (a 60 y a 45 s), a 35 s 21,3, a 25 s 18,3, a
##      20 s y por debajo 16,6; alba 31,6 (a 60 y a 45 s), a 35 s 27,6, a 25 s 23,8,
##      a 20 s y por debajo 21,1; apagada 9,2. La exposición: 1 → 0,856 → 0,712 →
##      0,64 de noche y 1,12 → 0,959 → 0,798 → 0,717 de alba. Un toque que sube la
##      vela de 15 a 60 s aclara la sala sin saltos: 0,74 a la décima, 0,95 a los
##      0,6 s y 0,99 al segundo.
##
##   Los valores de base se guardan al montar y `reiniciar_noche()` vuelve a
##   ellos (y a la penumbra). Con `noche == null` la sala es la de siempre.
##
## Lo continuo lo lee `actualizar()` de `noche` en cada cuadro; los sucesos los
## dispara la escena con las funciones públicas. La escena puede preguntar dónde
## cae la llama del cirio (`llama_en_pantalla()`) y la caja del candelero
## (`candelero_en_pantalla()`), en fracción de la pantalla, para no pintar encima.
## Y puede esconderlo entero (`ver_candelero(false)`, con `[ayuda] vela_2d = true`,
## que pone en su lugar el panel plano de la prueba): mientras está escondido no
## se ve nada suyo, tampoco lo que nazca después (jirón, gota, chispas, humo), no
## tiene llama ni caja en pantalla y la luz de la sala sigue igual.

const Noche := preload("res://cripta3d/prueba/noche.gd")
const RUTA_CANDELERO := "res://cripta3d/una_noche/mundo/candelero.gd"
## LOS MÓDULOS DE LA DEMO. Un módulo de aquí con el MISMO nombre que uno de
## siempre lo sustituye solo en la demo (se mira antes que en la mesa grande y
## que en la cripta de siempre). Lo normal es que herede del de siempre y cambie
## solo lo suyo, con un interruptor de `numeros.cfg` que, apagado, deja todo
## como estaba.
const RUTA_NOCHE := "res://cripta3d/una_noche/mundo/%s.gd"

## La noche que se enseña (vale una ReglasNoche); null = sala quieta.
var noche: Noche = null
## El lector de `numeros.cfg` (un `Numeros`), para que los módulos pregunten sus
## interruptores con `interruptor()`. null = sin números: cada uno, su valor por
## defecto.
var numeros: Object = null
## s; por debajo, vela baja.
var umbral_baja := 20.0
## EL ÁBSIDE: 0 nada, 1 el aro en la boca de la ESCALINATA (se puede subir), 2 encendido. Lo pone la
## escena en cada cuadro (`una_noche.gd::_que_aro`) y lo dibuja `mundo/subida.gd`.
var abside_ver := 0

## LA LUZ: por cuánto se multiplica la exposición de base en cada estado, y lo
## que tarda en llegar a él. Con estos, la luminancia media de la toma baja más de
## un 20 % en penumbra y con la vela baja, y la bola y las palas se siguen leyendo.
const LUZ_PENUMBRA := 0.60
const LUZ_BAJA := 0.64
const LUZ_ALBA := 1.12
const LUZ_APAGADA := 0.36
## LA RAMPA: desde cuántas veces `umbral_baja` empieza a bajar la luz con la vela
## (forma, no balance: con `umbral_baja` = 20 s, desde 45 s).
const RAMPA_DESDE := 2.25
## Cómo sigue la luz a la vela dentro de un mismo estado: una constante de tiempo
## (s). Con 0,3, un toque que sube la vela de 15 a 60 s aclara la sala al 96 % en
## un segundo.
const T_SIGUE := 0.3
const T_ENCENDER := 1.2
const T_ALBA := 3.0
const T_APAGAR := 0.6
const T_PENUMBRA := 1.0
## Con la noche terminada, el candelero entero luce menos (fracción de su brillo,
## en lineal: medido en captura, el recorte de las tres velitas encendidas baja de
## 50,6 de luminancia a 32,2, el 64 %).
const BRILLO_APAGADO := 0.4
## EL ALBA: hacia dónde van el ambiente, la niebla y la luna, y cuánto sube la luna.
const ALBA_AMBIENTE := Color(0.62, 0.46, 0.38)
const ALBA_NIEBLA := Color(0.17, 0.11, 0.09)
const ALBA_LUNA := Color(1.0, 0.70, 0.50)
const ALBA_LUNA_ENERGIA := 1.35

const _NORMAL := 0
const _PENUMBRA := 1
const _ALBA := 3
const _APAGADA := 4

var _candelero: Object = null
var _disco: Object = null
var _rotulo: Object = null
var _mejoras: Object = null
var _velas_sala: Object = null
var _subida: Object = null
## Lo que la noche llevaba derramado la última vez que se miró: la diferencia es lo
## que se acaba de perder (`derrame`).
var _derramado_antes := 0.0
## La escena que cuelga este mundo, si es una que se puede poner en pausa.
var _escena: Node = null
## Si se ve el candelero (lo esconde la escena con `vela_2d`).
var _candelero_visto := true
## La base, guardada al montar.
var _base_exposicion := 1.0
var _base_ambiente := Color.WHITE
var _base_ambiente_r := Color.WHITE
var _base_niebla := Color.BLACK
var _base_niebla_r := Color.BLACK
var _base_luna := Color.WHITE
var _base_luna_energia := 1.0
var _con_base := false
## Lo que hay ahora y hacia dónde va.
var _luz := 1.0
var _calor := 0.0
var _apagado := 0.0
var _estado := _NORMAL
var _desde_luz := 1.0
var _desde_calor := 0.0
var _desde_apagado := 0.0
var _t := 0.0
var _dura := 1.0

func _cargar_modulo(nombre: String, ruta: String = "") -> void:
	if ruta == "" and ResourceLoader.exists(RUTA_NOCHE % nombre):
		ruta = RUTA_NOCHE % nombre
	super._cargar_modulo(nombre, ruta)

## La escena le da al mundo sus reglas y sus números (una línea, en
## `una_noche.gd::_nuevo_mundo`). Se puede llamar más de una vez.
func enchufar_noche(la_noche: Noche, los_numeros: Object) -> void:
	noche = la_noche
	numeros = los_numeros

## Lo que diga `numeros.cfg` en [apartado] clave, si hay números enchufados y
## traen esa clave; si no, `por_defecto`. Los módulos lo preguntan en cada
## cuadro: los números se releen al empezar cada noche.
func interruptor(apartado: String, clave: String, por_defecto: bool) -> bool:
	if numeros == null or not numeros.has_method("dame"):
		return por_defecto
	return bool(numeros.call("dame", apartado, clave, por_defecto))

## Lo mismo que `interruptor()`, para una clave que es un NÚMERO (como `[sala]
## campana_grande`). Sin números o sin la clave, `por_defecto`.
func numero(apartado: String, clave: String, por_defecto: float) -> float:
	if numeros == null or not numeros.has_method("dame"):
		return por_defecto
	return float(numeros.call("dame", apartado, clave, por_defecto))

## El juego está en la pausa: lo que late o se mueve por las mejoras y las chispas del
## derrame se quedan quietos. El mundo se sigue dibujando en la pausa (las llamas de la
## sala no se paran), así que se le pregunta a la escena, que es quien lo sabe. Sin una
## escena con pausa (`ver_sala`), nunca.
func en_pausa() -> bool:
	if not is_instance_valid(_escena):
		_escena = null
		var p := get_parent()
		while p != null:
			if "_estado" in p and p.get("Estado") is Dictionary and (p.get("Estado") as Dictionary).has("PAUSA"):
				_escena = p
				break
			p = p.get_parent()
	return _escena != null and int(_escena.get("_estado")) == int((_escena.get("Estado") as Dictionary)["PAUSA"])

func montar(la_mesa: MesaCripta) -> void:
	super.montar(la_mesa)
	_guardar_base()
	_cargar_modulo("candelero", RUTA_CANDELERO)
	_candelero = modulos.get("candelero")
	if _candelero != null and not _candelero_visto:
		_candelero.call("ver", false)
	# La campana del suelo (`mundo/disco.gd`): un módulo que solo tiene la demo.
	_cargar_modulo("disco")
	_disco = modulos.get("disco")
	# La palabra CAMPANA grabada en el suelo junto a cada disco (`mundo/rotulo.gd`,
	# con `[sala] rotulo_campana`; de serie no se ve).
	_cargar_modulo("rotulo")
	_rotulo = modulos.get("rotulo")
	# Lo que se ve de las mejoras (`mundo/mejoras.gd`, con `[mejoras] encendidas`;
	# apagadas no crea nada).
	_cargar_modulo("mejoras")
	_mejoras = modulos.get("mejoras")
	# Las velas que se quedan encendidas (`mundo/velas_sala.gd`): una por cada cera
	# ganada en toda la vida. No crea nada hasta que `poner_cera` pide alguna.
	_cargar_modulo("velas_sala")
	_velas_sala = modulos.get("velas_sala")
	# El ÁBSIDE encendido y el aro de la ESCALINATA (`mundo/subida.gd`, con `[sala] subir_vale`). Se
	# llama «subida» y no «abside» porque ese nombre ya es de la mesa grande: lo sustituiría.
	_cargar_modulo("subida")
	_subida = modulos.get("subida")
	if noche != null:
		reiniciar_noche()

func actualizar(delta: float) -> void:
	super.actualizar(delta)
	_derramado_antes = noche.repique_derramado if noche != null else 0.0
	_llevar_luz(delta)
	if _disco != null:
		_disco.call("actualizar", delta)
	if _rotulo != null:
		_rotulo.call("actualizar", delta)
	if _mejoras != null:
		_mejoras.call("actualizar", delta)
	if _subida != null:
		_subida.call("actualizar", delta)
	if _candelero != null:
		_pasar_al_candelero()
		_candelero.call("actualizar", delta)

func poner_calidad(n: int) -> void:
	super.poner_calidad(n)
	if _candelero != null and _candelero.has_method("calidad"):
		_candelero.call("calidad", calidad)
	if _disco != null and _disco.has_method("calidad"):
		_disco.call("calidad", calidad)

## Por cuánto multiplica su luz lo que no debe oscurecerse con la sala (el
## candelero, el disco): lo contrario de lo que la sala baja la exposición, y
## menos con la noche terminada.
func luz_compensada() -> float:
	return 1.0 / maxf(_luz, 0.05) * lerpf(1.0, BRILLO_APAGADO, _apagado)

# ------------------------------------------------------------------ los sucesos

## Se prende la llama; la sala sale de la penumbra.
func encender() -> void:
	if _candelero != null:
		_candelero.call("encender")

## La campana suena: el disco se vacía, y un jirón va del disco de la planta de la
## bola (si no está en pantalla, del de la otra planta; con `[sala] disco =
## false`, de la campana grande o de la esquila) al cirio; la esquila voltea.
func toque(segundos: float) -> void:
	if _disco != null:
		_disco.call("toque")
	if _candelero != null:
		_pasar_al_candelero()
		_candelero.call("toque", segundos)

## Se ha perdido la bola y con ella parte de lo juntado en la campana: chispas que caen
## de la esquila (si está puesta la campanilla) y, con `[sala] derrame_visible`, chispas
## de oro que se van de los discos por entre las palas, más cuantas más se pierdan. Lo
## perdido se saca de la noche: lo que ha subido `repique_derramado`.
func derrame() -> void:
	if _disco != null and noche != null:
		var perdido := noche.repique_derramado - _derramado_antes
		_derramado_antes = noche.repique_derramado
		if perdido > 0.0 and interruptor("sala", "derrame_visible", false):
			_disco.call("derrame", perdido)
	if _candelero != null:
		_candelero.call("derrame")

## Cera que cae del cirio.
func gota() -> void:
	if _candelero != null:
		_candelero.call("gota")

## Se enciende la velita n.
func hora(n: int) -> void:
	if _candelero != null:
		_candelero.call("hora", n)

## La cera de toda la vida de quien juega: una vela encendida en la sala por cada
## una. Al abrir la noche y cada vez que se gana cera; con 0 no hay nada. `de_golpe`, al
## empezar la noche de alguien: las suyas ya estaban encendidas, así que salen ardiendo.
func poner_cera(n: int, de_golpe: bool = false) -> void:
	if _velas_sala != null:
		_velas_sala.call("poner", n, de_golpe)

## La sala se calienta (lo lleva `actualizar` en cuanto la noche dice `alba`;
## esto lo empieza ya, por si la escena llega antes).
func alba() -> void:
	_ir_a(_ALBA)

## Humo, sala a oscuras.
func apagar() -> void:
	if _candelero != null:
		_candelero.call("apagar")
	_ir_a(_APAGADA)

## Todo como al empezar: cirio sin llama, penumbra (sin noche, la luz de base).
func reiniciar_noche() -> void:
	_derramado_antes = noche.repique_derramado if noche != null else 0.0
	if _disco != null:
		_disco.call("reiniciar")
	if _mejoras != null:
		_mejoras.call("reiniciar")
	abside_ver = 0
	if _subida != null:
		_subida.call("reiniciar")
	if _candelero != null:
		_pasar_al_candelero()
		_candelero.call("reiniciar")
	_estado = _estado_pedido()
	_luz = _objetivo()
	_calor = _calor_de(_estado)
	_apagado = _apagado_de(_estado)
	_desde_luz = _luz
	_desde_calor = _calor
	_desde_apagado = _apagado
	_t = _dura
	_aplicar_luz()

## Las cuentas del candelero: {"mallas", "triangulos", "llamadas"}.
func contar() -> Dictionary:
	if _candelero == null:
		return {"mallas": 0, "triangulos": 0, "llamadas": 0}
	return _candelero.call("contar")

## Se ve o no el candelero entero, con todo lo suyo (llama, ánimas, velitas,
## esquila, jirón, gota, chispas, humo), también lo que nazca mientras está
## escondido. Lo sigue moviendo `actualizar`: al volver está como debe. Se puede
## llamar en cada cuadro.
func ver_candelero(si: bool) -> void:
	_candelero_visto = si
	if _candelero != null:
		_candelero.call("ver", si)

## Dónde está la punta de la llama del cirio, en fracción de la pantalla (x de 0
## a 1 hacia la derecha, y de 0 a 1 hacia abajo). Sin llama, la punta del cirio.
## Sin candelero, escondido o sin cámara todavía, (-1, -1).
func llama_en_pantalla() -> Vector2:
	if _candelero == null or not _candelero_visto:
		return Vector2(-1.0, -1.0)
	return _candelero.call("llama_en_pantalla")

## La caja del candelero entero (con el cirio a tope y su llama), en fracción de
## la pantalla. Sin candelero, escondido o sin cámara todavía, vacía.
func candelero_en_pantalla() -> Rect2:
	if _candelero == null or not _candelero_visto:
		return Rect2()
	return _candelero.call("candelero_en_pantalla")

# ------------------------------------------------------------------- la luz

func _guardar_base() -> void:
	if entorno == null:
		return
	_base_exposicion = entorno.tonemap_exposure
	_base_ambiente = entorno.ambient_light_color
	_base_niebla = entorno.fog_light_color
	if entorno_reflejo != null:
		_base_ambiente_r = entorno_reflejo.ambient_light_color
		_base_niebla_r = entorno_reflejo.fog_light_color
	if luz_luna != null:
		_base_luna = luz_luna.light_color
		_base_luna_energia = luz_luna.light_energy
	_con_base = true

## El estado de la sala. La vela baja no es un estado: es la rampa, dentro de
## NORMAL y de ALBA (también después del alba la vela baja oscurece).
func _estado_pedido() -> int:
	if noche == null:
		return _NORMAL
	if noche.terminada:
		return _APAGADA
	if noche.alba:
		return _ALBA
	if not noche.encendida:
		return _PENUMBRA
	return _NORMAL

static func _luz_de(estado: int) -> float:
	match estado:
		_PENUMBRA:
			return LUZ_PENUMBRA
		_ALBA:
			return LUZ_ALBA
		_APAGADA:
			return LUZ_APAGADA
	return 1.0

static func _calor_de(estado: int) -> float:
	return 1.0 if estado == _ALBA else 0.0

static func _apagado_de(estado: int) -> float:
	return 1.0 if estado == _APAGADA else 0.0

static func _tarda(estado: int) -> float:
	match estado:
		_PENUMBRA:
			return T_PENUMBRA
		_ALBA:
			return T_ALBA
		_APAGADA:
			return T_APAGAR
	return T_ENCENDER

## LA RAMPA: por cuánto se multiplica la luz con esta vela (1 con vela de sobra,
## `LUZ_BAJA` por debajo del umbral, en línea recta entre medias).
func _por_la_vela() -> float:
	if noche == null or not noche.encendida:
		return 1.0
	var desde := umbral_baja * RAMPA_DESDE
	if noche.vela >= desde:
		return 1.0
	if noche.vela <= umbral_baja:
		return LUZ_BAJA
	return lerpf(LUZ_BAJA, 1.0, (noche.vela - umbral_baja) / maxf(desde - umbral_baja, 0.001))

## La luz a la que va la sala ahora mismo.
func _objetivo() -> float:
	var l := _luz_de(_estado)
	if _estado == _NORMAL or _estado == _ALBA:
		l *= _por_la_vela()
	return l

func _ir_a(estado: int) -> void:
	if estado == _estado:
		return
	_estado = estado
	_desde_luz = _luz
	_desde_calor = _calor
	_desde_apagado = _apagado
	_t = 0.0
	_dura = _tarda(estado)

func _llevar_luz(delta: float) -> void:
	if not _con_base:
		return
	_ir_a(_estado_pedido())
	var objetivo := _objetivo()
	if _t < _dura:
		# Al cambiar de estado, una transición con su tiempo (hacia un objetivo que
		# puede moverse con la vela: acaba justo en él).
		_t = minf(_t + delta, _dura)
		var f := smoothstep(0.0, 1.0, _t / _dura)
		_luz = lerpf(_desde_luz, objetivo, f)
		_calor = lerpf(_desde_calor, _calor_de(_estado), f)
		_apagado = lerpf(_desde_apagado, _apagado_de(_estado), f)
	else:
		# Dentro de un estado, la luz sigue a la vela con suavidad.
		_luz = lerpf(_luz, objetivo, 1.0 - exp(-delta / T_SIGUE))
		_calor = _calor_de(_estado)
		_apagado = _apagado_de(_estado)
	_aplicar_luz()

func _aplicar_luz() -> void:
	if not _con_base:
		return
	entorno.tonemap_exposure = _base_exposicion * _luz
	entorno.ambient_light_color = _base_ambiente.lerp(ALBA_AMBIENTE, _calor)
	entorno.fog_light_color = _base_niebla.lerp(ALBA_NIEBLA, _calor)
	if entorno_reflejo != null:
		entorno_reflejo.ambient_light_color = _base_ambiente_r.lerp(ALBA_AMBIENTE, _calor)
		entorno_reflejo.fog_light_color = _base_niebla_r.lerp(ALBA_NIEBLA, _calor)
	if luz_luna != null:
		luz_luna.light_color = _base_luna.lerp(ALBA_LUNA, _calor)
		luz_luna.light_energy = _base_luna_energia * lerpf(1.0, ALBA_LUNA_ENERGIA, _calor)

# --------------------------------------------------------------- al candelero

func _pasar_al_candelero() -> void:
	var c := _candelero
	c.set("compensa", 1.0 / maxf(_luz, 0.05))
	# El PABILO: con la bola en un raíl la vela no arde, y su llama se queda quieta y pálida.
	var las_mejoras: Object = noche.get("mejoras") if noche != null else null
	c.set("guardada", las_mejoras != null and bool(las_mejoras.get("pabilo_guarda")))
	c.set("brillo", lerpf(1.0, BRILLO_APAGADO, _apagado))
	# La campanilla colgada junto al cirio, y de dónde sale el jirón del toque.
	c.set("campanilla", interruptor("sala", "campanilla", false))
	var del_disco := _disco != null and int(_disco.call("visibles")) > 0
	c.set("disco", del_disco)
	if del_disco:
		c.set("origen_jiron", _disco.call("punto_jiron"))
		c.set("origen_jiron_otro", _disco.call("punto_jiron_otro"))
	if noche == null:
		c.set("alto", 1.0)
		c.set("carga", 0.0)
		c.set("armada", false)
		c.set("encendida", false)
		c.set("terminada", false)
		c.set("alba", false)
		c.set("baja", false)
		c.set("animas", 0.0)
		c.set("horas", 0)
		c.set("horas_alba", 4)
		return
	c.set("alto", noche.vela / maxf(noche.vela_tope, 0.001))
	c.set("carga", noche.carga)
	c.set("armada", noche.armada)
	c.set("encendida", noche.encendida)
	c.set("terminada", noche.terminada)
	c.set("alba", noche.alba)
	c.set("baja", noche.encendida and not noche.terminada and noche.vela < umbral_baja)
	c.set("animas", noche.animas / maxf(noche.animas_por_hora, 0.001))
	c.set("horas", noche.horas_cumplidas)
	c.set("horas_alba", noche.horas_alba)
