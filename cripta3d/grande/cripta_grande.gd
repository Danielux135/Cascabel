extends "res://cripta3d/cripta_3d.gd"

## LA CRIPTA CON LA MESA GRANDE. La escena de siempre con otra mesa debajo y el
## mundo que la dibuja. Lo que comparte con la prueba sobre la mesa grande
## (`prueba_grande.gd`) vive en ayudantes de esta carpeta, porque las dos escenas
## heredan de sitios distintos:
##
##   camara_grande.gd   la cámara de juego que sigue a la bola al ÁBSIDE
##   reglas_grande.gd   lo que pagan y cómo se llaman las piezas nuevas
##
##     Godot --path <repo> res://cripta3d/grande/cripta_grande.tscn

const MesaGrande := preload("res://cripta3d/grande/mesa_grande.gd")
const MundoGrande := preload("res://cripta3d/grande/mundo_grande.gd")
const CamaraGrande := preload("res://cripta3d/grande/camara_grande.gd")
const ReglasGrande := preload("res://cripta3d/grande/reglas_grande.gd")

var _camara_grande := CamaraGrande.new()
var _reglas_grande := ReglasGrande.new()

## Además de las opciones de siempre: `-- --vista=abside` arranca con la vista fija
## del ÁBSIDE (la de la tecla C detrás de CRIATURA).
func _ready() -> void:
	_camara_grande.fija = "--vista=abside" in OS.get_cmdline_user_args()
	super._ready()
	get_window().title = "Cascabel 3D · CRIPTA MAYOR"
	# El sello grande sigue diciendo CRIPTA, que es el sitio; debajo, cuál de las
	# dos mesas es, para que nadie crea que está en la de siempre.
	marcador.sello_pie = "MAYOR · LA MESA GRANDE"

## Lo que se lee en el telón mientras carga (en web, medio minuto la primera vez).
func _titulo_mesa() -> String:
	return "CRIPTA MAYOR"

func _nueva_mesa() -> MesaCripta:
	return MesaGrande.new()

func _nuevo_mundo() -> MundoCripta:
	return MundoGrande.new()

# ------------------------------------------------------------------------ cámara

func _process(delta: float) -> void:
	_camara_grande.avanzar(self, delta)
	super._process(delta)
	_camara_grande.colocar_vista_fija(self)

func _seguimiento(t: float) -> Array:
	return _camara_grande.toma(self, super._seguimiento(t))

func _unhandled_key_input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if tecla != null and tecla.pressed and not tecla.echo \
			and tecla.physical_keycode == KEY_C and _camara_grande.tecla_camara(self):
		return
	super._unhandled_key_input(evento)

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
