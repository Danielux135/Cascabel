extends RefCounted

## LA NOCHE: las reglas nuevas de `RUMBO.md` (3.2 la campana y 3.3 la vela),
## como lógica pura. Sin nodos, sin mesa, sin ficheros: se le cuentan sucesos
## (un golpe, una entrada a un raíl, un drenaje, el tiempo que pasa) y se le
## pregunta el estado.
##
## Da LO MISMO que la medida en Python que la calculó
## (`cascabel-rumbo/medidas/vela/motor.py`, variante «a», sin dones, y
## `ronda3/r1_noche_noche3.py`, configuración V3 sin dones), con dos
## diferencias hechas a propósito:
##   1. los 30 s a los que la vela se enciende sola son de JUEGO fuera del saque,
##      no de reloj total;
##   2. «en el saque» lo dice la escena mirando la bola (`poner_en_saque`), no
##      una lista de sucesos.
##
## Quien la usa (la escena de la prueba, o `sonda_noche.gd`) escucha la mesa y
## llama: `golpe`, `entra_rail`, `completa_rail`, `falla_rail`, `drena`,
## `saque`, y cada tic `poner_en_saque` y `avanzar`.

# --- los números (todos se pueden cambiar antes de `reiniciar()`)
var vela_inicial := 170.0
var vela_tope := 200.0
var vela_por_drenaje := 8.0
var precio_hora_1 := 250.0     # repique que vale un segundo de vela en la hora 1
var animas_por_hora := 180.0   # segundos ganados con la campana que pide cada hora
var subida_precio := 1.2       # cada hora cuesta esto más. Sin dones, 1,2 (RUMBO paso 3); con dones sería 1,6
var regalo_hora := 20.0
var horas_alba := 4
var encendido_solo := 30.0     # s de juego (fuera del saque) a los que la vela se enciende sola
var carga_entradas := 2.1      # entradas limpias que llenan la campana
var sonando_tiempo := 4.0      # s tras un toque en los que no carga
var derrame := 0.5             # parte del repique que se pierde al drenar
var con_vela := true           # false: solo campana y repique (se lleva «en sombra» mientras se juega la mesa de hoy)

# --- el estado (de solo lectura para los de fuera)
var repique := 0.0             # lo que hay ahora en la campana
var carga := 0.0               # 0..1
var llena_por := ""            # el raíl que la llenó y que hay que COMPLETAR para armarla; "" si ninguno
var armada := false
var sonando := 0.0             # s que le quedan sonando
var vela := 170.0
var encendida := false
var en_saque := true
var hora := 1                  # la hora en curso (1 la primera)
var animas := 0.0              # s ganados en la hora en curso, de 0 a animas_por_hora
var precio := 250.0            # repique por segundo de vela, ahora
var horas_cumplidas := 0
var alba := false
var terminada := false         # la vela se ha apagado
var reloj := 0.0               # s desde `reiniciar()`, todo el tiempo
var reloj_juego := 0.0         # s fuera del saque
var visitas_sarcofago := 0     # en el ciclo de campana en curso
# --- acumulados, para los resúmenes
var toques := 0
var repique_sumado := 0.0      # todo lo que ha sumado, bruto
var repique_soltado := 0.0     # lo que ha bajado de la campana en los toques
var repique_derramado := 0.0   # lo perdido al drenar
var mayor_toque := 0.0
var drenajes := 0
var instantes_toque: Array[float] = []   # `reloj` de cada toque
var instantes_hora: Array[float] = []    # `reloj` en que se cumplió cada hora

signal repique_cambiado(valor: float)
signal campana_cambiada(carga: float, llena: bool, armada: bool)   # llena = carga a tope y sin armar
signal campana_tocada(rail: String, soltado: float, segundos: float)   # segundos de vela que ha dado (0 sin vela)
signal derramado(perdido: float)
signal vela_encendida()
signal vela_golpe(cambio: float)          # saltos de la vela: +toque, +regalo, -drenaje (no el arder)
signal hora_cumplida(numero: int)         # 1, 2, 3...
signal amanece()                          # al cumplir la hora `horas_alba`
signal vela_apagada()

## Lo que suma cada golpe. El SARCÓFAGO va aparte: 5.000 / 2^visitas.
const PUNTOS := {"bumper": 100.0, "sling": 30.0, "diana": 250.0, "banco": 2500.0,
	"torno": 80.0}
const SARCOFAGO := 5000.0
## Los cuatro raíles que pagan, y lo que pagan al COMPLETARLOS. Son también los
## únicos que tocan la campana armada.
const RAILES_QUE_PAGAN := {"orbita": 1500.0, "cometa": 1200.0, "estacion": 1500.0,
	"gusano": 800.0}
## El saque: ni carga, ni arma, ni toca.
const SAQUE := "lanzadera"
const TOLERANCIA := 1e-9

func _init() -> void:
	reiniciar()

## Todo a cero con los números puestos; la bola empieza en el saque.
func reiniciar() -> void:
	repique = 0.0
	carga = 0.0
	llena_por = ""
	armada = false
	sonando = 0.0
	vela = minf(vela_inicial, vela_tope)
	encendida = false
	en_saque = true
	hora = 1
	animas = 0.0
	precio = precio_hora_1
	horas_cumplidas = 0
	alba = false
	terminada = false
	reloj = 0.0
	reloj_juego = 0.0
	visitas_sarcofago = 0
	toques = 0
	repique_sumado = 0.0
	repique_soltado = 0.0
	repique_derramado = 0.0
	mayor_toque = 0.0
	drenajes = 0
	instantes_toque.clear()
	instantes_hora.clear()

# ------------------------------------------------------------------- el tiempo

func avanzar(dt: float) -> void:
	reloj += dt
	if sonando > 0.0:
		sonando = maxf(sonando - dt, 0.0)
		# Restar 480 veces un 120-avo a 4 no da cero: deja 1e-14, y con eso la
		# campana seguiría «sonando» un tic de más. La regla dice 4 s justos (una
		# entrada a los 4,000 s del toque ya carga), que es lo que cuentan la medida
		# y la hoja de resultados.
		if sonando < 1e-9:
			sonando = 0.0
		if sonando <= 0.0:
			_avisar_campana()
	if not con_vela or terminada or en_saque:
		return
	var arde := dt
	if not encendida:
		reloj_juego += dt
		if reloj_juego < encendido_solo:
			return
		# Se enciende sola a mitad de este tic: arde solo lo que sobra.
		arde = reloj_juego - encendido_solo
		_encender()
	else:
		reloj_juego += dt
	vela -= arde
	if vela <= 0.0:
		_apagar()

## Se sirve una bola: la vela deja de arder hasta que salga del saque.
func saque() -> void:
	en_saque = true

## La escena lo dice cada tic: la bola sigue en el carril o dentro del CAMPANARIO.
func poner_en_saque(valor: bool) -> void:
	en_saque = valor

# ------------------------------------------------------------------ los sucesos

## "bumper" | "sling" | "diana" | "banco" | "torno" | "sarcofago" → lo que ha sumado.
func golpe(tipo: String) -> float:
	if terminada:
		return 0.0
	var suma := 0.0
	if tipo == "sarcofago":
		suma = SARCOFAGO / pow(2.0, float(visitas_sarcofago))
		visitas_sarcofago += 1
	elif PUNTOS.has(tipo):
		suma = float(PUNTOS[tipo])
	if suma > 0.0:
		_sumar(suma)
	return suma

func entra_rail(nombre: String, ratio2: float) -> void:
	if terminada or nombre == SAQUE:
		return
	if armada or llena_por != "" or sonando > 0.0:
		return
	carga = minf(carga + ratio2 / carga_entradas, 1.0)
	if carga >= 1.0 - TOLERANCIA:
		llena_por = nombre
	_avisar_campana()

func completa_rail(nombre: String) -> void:
	if terminada:
		return
	if RAILES_QUE_PAGAN.has(nombre):
		_sumar(float(RAILES_QUE_PAGAN[nombre]))
	if armada and RAILES_QUE_PAGAN.has(nombre):
		_tocar(nombre)
	elif llena_por != "" and llena_por == nombre:
		# La salida que arma no toca.
		armada = true
		llena_por = ""
		_avisar_campana()

## No llegó arriba, o volvió por donde entró. Si era el que la llenó, la carga se
## queda a tope y la llena el siguiente raíl en que se entre.
func falla_rail(nombre: String) -> void:
	if terminada:
		return
	if llena_por != "" and llena_por == nombre:
		llena_por = ""
		_avisar_campana()

func drena() -> void:
	if terminada:
		return
	drenajes += 1
	var perdido := repique * derrame
	repique -= perdido
	repique_derramado += perdido
	derramado.emit(perdido)
	if perdido != 0.0:
		repique_cambiado.emit(repique)
	# Armada se queda como estaba; lo que estaba a medias, no.
	var cambia := llena_por != "" or sonando > 0.0
	llena_por = ""
	sonando = 0.0
	if cambia:
		_avisar_campana()
	if con_vela and encendida:
		vela -= vela_por_drenaje
		vela_golpe.emit(-vela_por_drenaje)
		if vela <= 0.0:
			_apagar()

# --------------------------------------------------------------- las preguntas

## Lo que daría AHORA ese repique en vela, con la regla de «cada hora a su
## precio». Cuenta los regalos de las horas que cumpliría y NO el tope de la vela
## (es lo que vale el repique, no lo que cabe).
func segundos_de(rep: float) -> float:
	var s := 0.0
	var an := animas
	var pr := precio
	var r := rep
	var vueltas := 0
	while r > 0.0 and vueltas < 1000:
		vueltas += 1
		var falta := (animas_por_hora - an) * pr
		if r >= falta:
			r -= falta
			s += animas_por_hora - an + regalo_hora
			an = 0.0
			pr *= subida_precio
		else:
			s += r / pr
			r = 0.0
	return s

func estado_campana() -> String:
	if sonando > 0.0:
		return "SONANDO"
	if armada:
		return "ARMADA"
	if carga >= 1.0 - TOLERANCIA:
		return "LLENA"
	return "CARGANDO"

func resumen() -> Dictionary:
	return {"toques": toques, "repique_sumado": repique_sumado,
		"repique_soltado": repique_soltado, "repique_derramado": repique_derramado,
		"mayor_toque": mayor_toque, "drenajes": drenajes,
		"instantes_toque": instantes_toque.duplicate(),
		"instantes_hora": instantes_hora.duplicate(),
		"reloj": reloj, "reloj_juego": reloj_juego, "horas_cumplidas": horas_cumplidas,
		"alba": alba, "vela": vela}

# ------------------------------------------------------------------- por dentro

func _sumar(suma: float) -> void:
	repique += suma
	repique_sumado += suma
	repique_cambiado.emit(repique)

func _avisar_campana() -> void:
	campana_cambiada.emit(carga, carga >= 1.0 - TOLERANCIA and not armada, armada)

func _encender() -> void:
	if encendida:
		return
	encendida = true
	vela_encendida.emit()

func _apagar() -> void:
	vela = 0.0
	terminada = true
	vela_apagada.emit()

func _tocar(rail: String) -> void:
	var soltado := repique
	repique = 0.0
	visitas_sarcofago = 0
	armada = false
	carga = 0.0
	sonando = sonando_tiempo
	toques += 1
	repique_soltado += soltado
	mayor_toque = maxf(mayor_toque, soltado)
	instantes_toque.append(reloj)
	var antes := vela
	if con_vela:
		_encender()
		# El repique entra en la vela HORA POR HORA, cada una a su precio.
		var rep := soltado
		while rep > 0.0:
			var falta := (animas_por_hora - animas) * precio
			if rep >= falta:
				rep -= falta
				vela += animas_por_hora - animas
				animas = 0.0
				horas_cumplidas += 1
				hora += 1
				precio *= subida_precio
				vela += regalo_hora
				instantes_hora.append(reloj)
				hora_cumplida.emit(horas_cumplidas)
				if horas_cumplidas == horas_alba:
					alba = true
					amanece.emit()
			else:
				animas += rep / precio
				vela += rep / precio
				rep = 0.0
		# El tope, al final del toque y no en cada vuelta.
		vela = minf(vela, vela_tope)
	var segundos := vela - antes
	repique_cambiado.emit(repique)
	_avisar_campana()
	campana_tocada.emit(rail, soltado, segundos)
	if segundos != 0.0:
		vela_golpe.emit(segundos)
