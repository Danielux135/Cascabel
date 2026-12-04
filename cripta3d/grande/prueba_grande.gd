extends "res://cripta3d/prueba/prueba.gd"

## LA PRUEBA DE MANOS SOBRE LA MESA GRANDE. Es la prueba de siempre
## (`cripta3d/prueba/prueba.gd`: A MI AIRE, APUNTAR CONTRA APORREAR, LA NOCHE y la
## grabadora) sin tocarla, con cuatro cosas cambiadas:
##
##   · la mesa y el mundo, los de la mesa grande;
##   · la cámara de juego, que sigue a la bola al ÁBSIDE (`camara_grande.gd`);
##   · las reglas y los rótulos de las piezas nuevas (`reglas_grande.gd`);
##   · los tres ganchos que la prueba trae para otra mesa: su nombre («grande»,
##     para que la hoja no mezcle las dos mesas), sus zonas (ÁBSIDE y NAVE) y el
##     nombre de cada pieza, para que las nuevas salgan aparte de las viejas.
##
##     Godot --path <repo> res://cripta3d/grande/prueba_grande.tscn
##     (o `cripta3d/prueba/JUGAR_MESA_GRANDE.bat`)
##
## LO QUE SIGUE VALIENDO SIN CAMBIAR NADA (mirado):
##   · Por dónde se pierde la bola (`pie_y`, `pie_izq`, `pie_der`): el pie de la
##     NAVE es el de siempre, pieza por pieza, y en el ÁBSIDE no se pierde (lo que
##     cae entre sus palas baja por un sumidero a la nave).
##   · El saque es el tiempo dentro del raíl «lanzadera» (el CAMPANARIO): sigue
##     llamándose así y es el índice 0. Solo que ahora es más largo, porque sube
##     hasta el ÁBSIDE.

const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const MundoGrande := preload("res://cripta3d/grande/mundo_grande.gd")
const CamaraGrande := preload("res://cripta3d/grande/camara_grande.gd")
const ReglasGrande := preload("res://cripta3d/grande/reglas_grande.gd")

var _camara_grande := CamaraGrande.new()
var _reglas_grande := ReglasGrande.new()

func _ready() -> void:
	_camara_grande.fija = "--vista=abside" in OS.get_cmdline_user_args()
	super._ready()

## Lo que se LEE en el cartel de inicio y en el título de la ventana: que nadie
## crea que está jugando la CRIPTA de siempre.
func _titulo_mesa() -> String:
	return "CRIPTA MAYOR"

## ARRIBA HAY RAÍLES QUE CARGAN LA CAMPANA Y NO LA TOCAN (ESCALINATA y ALTAR; las
## reglas de la noche no se han tocado). Con la campana armada, el rótulo dice
## dónde están los que sí.
const PIES_NOCHE_GRANDE := {"carga": "SE CARGA EN LOS RAÍLES",
	"toca": "EL REPIQUE BAJA A LA VELA", "armada": "LA TOCA UN RAÍL DE LA NAVE",
	"llena": "UN RAÍL LA ARMA"}

func _pies_de_la_noche() -> Dictionary:
	return PIES_NOCHE_GRANDE

## En esta mesa la noche se alarga: sin manos pasó de 12 minutos (ESTADO.md).
func _cuanto_dura_la_noche() -> String:
	return "más de 10 minutos"

func _texto_mesa_libre() -> String:
	return "MESA LIBRE — La mesa grande sin reloj, con sus criaturas. No se apunta nada."

## Con la vista fija del ÁBSIDE puesta (la C), «no veo la bola» apunta esa cámara
## y no la que hubiera debajo.
func _nombre_de_camara() -> String:
	return "ÁBSIDE" if _camara_grande.fija else super._nombre_de_camara()

func _nueva_mesa() -> MesaCripta:
	return MesaGrande.new()

func _nuevo_mundo() -> MundoCripta:
	return MundoGrande.new()

# ------------------------------------------------------------- lo que lee la hoja

func _nombre_mesa() -> String:
	return "grande"

func _zonas_de_mesa() -> PackedStringArray:
	return _reglas_grande.zonas_de_mesa()

func _rotulo_de_pieza(tipo: String, i: int, donde: Vector2) -> String:
	return _reglas_grande.rotulo_de_pieza(mesa as MesaGrande, tipo, i, donde)

# ------------------------------------------------------------------------ cámara

func _process(delta: float) -> void:
	_camara_grande.avanzar(self, delta)
	super._process(delta)
	_camara_grande.colocar_vista_fija(self)

func _seguimiento(t: float) -> Array:
	return _camara_grande.toma(self, super._seguimiento(t))

## La C llega aquí por `_teclas_de_mirar` (la prueba deja pasar las teclas de
## mirar a la escena de siempre, saltándose esta) y, en MESA LIBRE, por
## `_tecla_de_mesa_libre`.
func _teclas_de_mirar(evento: InputEvent, k: Key) -> void:
	if k == KEY_C and _camara_grande.tecla_camara(self):
		return
	super._teclas_de_mirar(evento, k)

func _tecla_de_mesa_libre(k: Key) -> bool:
	return k == KEY_C and _camara_grande.tecla_camara(self)

# ----------------------------------------------------------------------- reglas

func _preparar_cuentas() -> void:
	super._preparar_cuentas()
	_reglas_grande.preparar_cuentas(self)

func _conectar_reglas() -> void:
	super._conectar_reglas()
	_reglas_grande.conectar(self)

func _al_completar(punto: Vector2, indice: int) -> void:
	if not _reglas_grande.al_completar(self, indice):
		super._al_completar(punto, indice)

func _refrescar_marcador() -> void:
	var t_vista: float = marcador._vista_t if marcador != null else 0.0
	super._refrescar_marcador()
	_reglas_grande.refrescar_marcador(self)
	_camara_grande.nombre_de_vista(self, t_vista)

## En LA NOCHE la prueba avisa cada visita a un platillo como «SARCÓFAGO» (todos
## los platillos son el sarcófago para `noche.gd`). Aquí el RELICARIO dice su
## nombre: mientras se cuenta su golpe, el aviso cambia una palabra por otra. LO
## QUE PAGA es lo mismo: en la noche el RELICARIO paga hoy igual que el SARCÓFAGO
## y comparte con él la cuenta de visitas (sin decidir).
var _golpe_relicario := false

func _golpe(tipo: String, dato: Variant, donde: Vector2 = Vector2.INF) -> void:
	_golpe_relicario = tipo == "sarcofago" and int(dato) == MesaGrande.PLATILLO_RELICARIO
	super._golpe(tipo, dato, donde)
	_golpe_relicario = false

func _avisar(texto: String, col: Color) -> void:
	if _golpe_relicario:
		texto = texto.replace(_reglas_grande.rotulo("platillo"), _reglas_grande.rotulo("relicario"))
	super._avisar(texto, col)
