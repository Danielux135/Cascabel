extends "res://cripta3d/mesa_cripta.gd"

## LA MESA DE LA PRUEBA. Es `mesa_cripta.gd` con dos cosas encima, y ninguna
## mueve una pieza ni cambia un rebote:
##
##   1. DICE lo limpia que ha sido cada entrada a un raíl (`rail_entrado`), que
##      es el número con el que la campana se carga y que la mesa no enseñaba.
##      Sale siempre, con la campana de hoy y con la nueva: quien apunta lo que
##      pasa en la partida lo necesita para rehacer la cuenta por su lado.
##
##   2. Con `campana_nueva` puesta, SE APARTA de la campana: ni la carga, ni la
##      arma, ni la toca, ni la desarma al servir bola. Lo decide quien escuche
##      (las reglas de `noche.gd`, a través de la escena), que es quien escribe
##      `carga`, `descarga_armada` y `descarga_restante` y emite
##      `carga_cambiada` y `descarga_empezada` para que el mundo y el marcador
##      la pinten como siempre.
##
## Con `campana_nueva` apagada es `MesaCripta` coma por coma: las tres funciones
## de abajo llaman a la de arriba sin tocar nada.
##
## POR QUÉ ASÍ Y NO EN `sim/`. La campana nueva de `RUMBO.md` (3.2) cambia tres
## cosas del motor: el saque no carga, llena se arma al COMPLETAR el raíl que la
## llenó, y drenar no la desarma. Las tres viven en `sim/mesa.gd`, que es del
## juego 2D y no se toca desde aquí. Como el motor llama a estas tres funciones
## por su nombre, basta con ponerse delante.

## Una entrada a un raíl: cuál, y (velocidad de entrada / velocidad de escape)².
## Un tiro limpio pasa de 1; uno que no llega carga como mucho 0,36.
signal rail_entrado(indice: int, ratio2: float)

var campana_nueva := false

func cargar_barra(r: Rampa, v_entrada: float) -> void:
	# La misma cuenta que `Mesa.cargar_barra`, sin el reparto: eso es lo que
	# cambia de una campana a otra.
	var escape := r.velocidad_escape if r.velocidad_escape > 0.0 \
		else p.carga_escape_llano
	var ratio := v_entrada / maxf(escape, 1.0)
	rail_entrado.emit(rampas.find(r), ratio * ratio)
	if campana_nueva:
		return
	super.cargar_barra(r, v_entrada)

## El motor la llama al COMPLETAR cualquier raíl con la campana armada, también
## el CAMPANARIO y la ESCALERA. Con la campana nueva esos dos no la tocan, así
## que aquí no la toca nadie: la toca quien lleva las reglas.
func gastar_descarga(punto: Vector2) -> bool:
	if campana_nueva:
		return false
	return super.gastar_descarga(punto)

## El motor la llama al servir bola. Con la campana nueva, perder la bola corta
## lo que le quedara de sonar y NADA MÁS: armada sigue armada y la carga no se
## toca.
func cortar_descarga() -> void:
	if not campana_nueva:
		super.cortar_descarga()
		return
	if descarga_restante > 0.0:
		descarga_restante = 0.0
		descarga_terminada.emit()
