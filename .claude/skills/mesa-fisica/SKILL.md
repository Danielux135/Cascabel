---
name: mesa-fisica
description: "Invariantes y trampas de Cascabel sobre la FÍSICA de la mesa: la bola como bloque de stats (nunca el radio), palas y cuna, rozamiento y rodadura, rampas como curvas, cuesta y Rampa.velocidad_escape, multibola y estado por bola, barridos de parámetros. Cárgala antes de tocar sim/bola.gd, sim/flipper.gd, sim/rampa.gd, sim/contacto.gd, sim/preparacion.gd, los parámetros de tacto de sim/parametros_mesa.gd o tests/sonda_rampas.gd, y cuando algo de tacto no se note o se sienta falso."
---

# Mesa: bola, palas, rampas y multibola

Texto movido LITERAL desde `CLAUDE.md` el 17-nov-2026: cada entrada conserva sus
medidas y las citas de Daniel y Fátima, que es lo que vale. Aquí no se resume.

- **Los invariantes son decisiones cerradas.** No se reabren sin que Daniel o
  Fátima lo pidan.
- **Una trampa nueva de este tema se escribe AQUÍ**, con su medida y su cita, y
  no en `CLAUDE.md`. Si es un invariante nuevo, además lleva su línea allí.
- Donde un texto diga "está en `CLAUDE.md`" o "ver Trampas", ahora es una de
  estas skills: el índice está en `CLAUDE.md`.

Vecinas: `mesa-geometria` (paredes, rincones, plantas, capas de altura) y `balance-run-medidas` (cómo medir sin engañarse).

## Invariantes

- **Mantener el flipper sigue siendo mantener el flipper.** Es una técnica
  de juego. No se le asigna ninguna habilidad a ese gesto.

- **Las rampas son curvas, no física simulada.** La bola se desengancha,
  recorre un spline y vuelve con la velocidad tangente.

- **Una rampa se cobra al COMPLETARLA, no al salir de ella.** Desde que tienen
  cuesta hay dos salidas —completarla, o volver por tu boca sin llegar— y solo
  la primera paga. Son dos señales distintas, `rampa_salida` y `rampa_devuelta`,
  y no se pueden juntar: si el fallo saliera por `rampa_salida`, el cañón te
  pagaría el golpe gordo por un tiro que no ha llegado y el umbral te abriría la
  caza por no llegar al umbral.

- **LA CUESTA COBRA ALTURA, NO LONGITUD DE CURVA.** `Rampa.velocidad_escape`
  descuenta energía por los píxeles que la bola SUBE, medidos sobre la propia
  curva. De ahí salen solas tres cosas que si no habría que escribir a mano: un
  túnel llano no cuesta nada, el regreso no se puede fallar porque solo baja, y
  mover un punto de control recalibra la rampa sin tocar ningún número.

- **TODAS las rampas que suben se pueden fallar.** Decisión de Fátima
  (ago-2026): *"todas las rampas han de tener esa mecánica de que puede no
  llegar; si hay que poner altura a las rampas, se pone."* Las cuatro que no la
  tienen es porque no suben —los dos túneles y el regreso— o porque Daniel la
  dejó cerrada a propósito: el umbral va a ser una puerta, y una puerta no se
  falla, se abre.

- **Una rampa con cuesta es ENERGÍA, no tres casos.** `v² = v0² − (escape·0,6)²·
  recorrido/largo`, y las tres bandas de `PROPÓSITO.md` §6 salen de ahí sin
  fronteras escritas a mano. Y la velocidad se CALCULA desde la distancia, nunca
  se acumula: integrándola, subir y volver a bajar devuelve un número parecido en
  vez del mismo, y una rampa que no es determinista deja de ser una curva y pasa
  a ser física simulada, que es justo lo que el invariante prohíbe.

- **Con multibola, drenar es que caiga LA ÚLTIMA.** Perder una bola mientras
  quedan otras en la mesa no cuesta ni vida, ni combo, ni contraataque: la señal
  `bola_drenada` solo salta con la última, y las demás salen por `bola_perdida`,
  que existe para el sonido y para nada más. Decisión de Daniel (ago-2026), y es
  lo que hace que la multibola sea un eje de build y no un adorno. Si dos caen en
  el mismo subpaso se cierra UN turno, no dos.

- **La bola es el bloque de stats del jugador. NUNCA el radio.** El invariante
  decía "solo en efectos, nunca en tamaño ni masa", y su razón escrita es que
  descuadra el hueco entre palas: **eso solo lo toca el radio**. Fátima lo abrió
  (ago-2026) a **rebote, gravedad y rodadura**, que no tocan el hueco, y ahí es
  donde viven "ligera", "pesada" y "rebotona". `radio_bola` sigue cerrado, con
  una lista de claves prohibidas en `Preparacion` y dos pruebas. **Y toda
  configuración de bola pasa las tres pruebas de jugabilidad** —llega a una pala,
  se puede atrapar en la cuna, no se queda encerrada rebotando—: una gravedad
  baja con rebote alto deja la bola botando en un palmo de mesa para siempre, y
  eso no da ningún error.

## Trampas

### Un número de tacto fuera del alcance de la mesa no es un número (ago-2026)

Fátima, jugando: *"no he sido capaz de quedarme a medias en ninguna rampa, hay
que revisar esas físicas"*. **Y la física no tenía nada que revisar.** El modelo
de energía de la cuesta está medido banda por banda en la batería, con sus dos
formas de fallar, tubo y carril, y las tres bandas de `PROPÓSITO.md` §6 salen
solas de la fórmula. Todo correcto.

Lo que estaba mal era el número. La bola engancha la subida por encima de 300
px/s y la mesa la limita a 1500, así que las entradas viven en `[300, 1500]`; la
frontera de "no llego" estaba en **384**. Una ventana de 84 px/s en un rango de
1200. Medido jugando: **3 fallos de 74 entradas, el 4 %** — y con la mediana de
entrada en 1500, que es el tope de la mesa, o sea que la mitad de los tiros
llegaban con cuatro veces la energía necesaria.

**La regla: un parámetro de tacto se mide contra lo que la mesa PRODUCE, no
contra sí mismo.** 640 es un número perfectamente razonable mirando la rampa; es
absurdo mirando el histograma de velocidades con las que se entra en ella. Y el
histograma cuesta una sonda de una tarde.

**Y el corolario, que es lo que hace la prueba escribible:** el rango de entrada
tiene dos extremos y los dos son fallos distintos. Por debajo del mínimo de
enganche, no se puede fallar. Por encima del tope de velocidad de la mesa, no se
puede coronar — con escape 2800 medimos **100 % de fallos**, o sea una rampa que
ya no es una rampa. La batería sujeta que la frontera cae entre los dos.

**Y hay una trampa dentro de la trampa: la distribución se REALIMENTA.** El
primer intento de barrer esto fue analítico —medir las velocidades de entrada una
vez con la cuesta apagada y aplicar la cuenta a cada valor de escape— y dio 35 %
de fallos donde jugando salían 2 %. La causa: con la cuesta apagada la bola
corona siempre, se queda en un bucle que vuelve a entrar a la misma velocidad y
ese bucle infla la muestra; con la cuesta puesta, el primer fallo lo rompe.
**Una bola que falla juega distinto**, así que un parámetro que cambia lo que
hace la bola se barre jugando, aunque cueste diez veces más.

### Una regla sacada de UNA rampa no vale para las nueve (ago-2026)

La tanda 0j dejó en la batería la comprobación de que la cuesta está calibrada:
*la frontera de "no llego" tiene que caer por encima de `velocidad_minima * 1,4`*.
El 1,4 salía de una medida buena —con la frontera en 384 contra un enganche de
300, la subida a la isla no se podía fallar— y **como regla general es falsa**:
da por hecho que las entradas se reparten por igual entre el enganche mínimo y el
tope de la mesa.

No se reparten así en ninguna rampa. En la órbita, que engancha a 500, la mitad
de las entradas cae entre 505 y 613 y la otra mitad se estira hasta 1169. La
regla pedía una frontera por encima de 700: en esa población es fallar dos de
cada tres, o sea lo contrario de lo que la regla creía estar protegiendo.

Al encender la cuesta en las cinco rampas, la regla tumbó cuatro pruebas de
valores que estaban MEDIDOS y bien. Lo que la sustituye es la medida:
`tests/sonda_rampas.gd` saca la banda de entrada real de cada boca y la prueba
comprueba que la frontera caiga dentro. **Una constante derivada de un caso se
escribe con el caso al lado, o el día que haya un segundo caso miente.**

### La cuesta cambió la mesa de abajo el DOBLE de lo que parecía (ago-2026)

Encender la cuesta en la órbita, el cañón y el retorno subió la duración de bola
del maniquí de **8,142 s a 17,874 s** y la huella de 16621 a 23569. Parece un
bucle nuevo y no lo es: **el maniquí ya se pasaba el 73 % de la bola dentro de la
órbita** (180 entradas en 60 bolas, sin cuesta). Lo que cambió no es cuántas
veces entra, es DÓNDE le deja la bola — la órbita completa la escupía por la boca
contraria, que baja al drenaje, y una fallada la devuelve a la boca por la que
entró, o sea a la pala. La cuesta no alargó la bola metiendo un bucle: le quitó a
la órbita el ser un billete rápido al desagüe.

Vale la pena por lo que enseña de cómo mirar una medida: **un número que se
duplica no dice qué ha cambiado.** Partirlo (cuesta sola / cuesta + descarga) y
contar entradas y tiempo-dentro-de-rampa costó una sonda de diez líneas y evitó
buscar un bucle que no existía.

## Más trampas, una por viñeta

- **Una bola rueda: no se sostiene en una cuesta.** El rozamiento de Coulomb
  sí puede sostenerla, así que aplicárselo a una bola apoyada la suelda al
  sitio. Por eso el contacto va en dos regímenes: por encima de
  `velocidad_rebote_minima` es un impacto y lleva Coulomb; por debajo está
  apoyada y solo lleva `rodadura`, que nunca puede vencer a la gravedad. Y lo
  que sostiene la bola en la pala levantada es **la forma de la cuna, no el
  rozamiento**: está medido que no depende de él.

- **Un frenado proporcional a la velocidad le pone VELOCIDAD LÍMITE a la
  bola.** `rodadura` es de esos: la límite vale
  `gravedad·sen(cuesta)/rodadura`, y si cae dentro del rango que la bola
  alcanza de verdad, la bola baja a velocidad constante y se ve falsa al
  instante —una bola con peso acelera—. Con `rodadura` a 20 la límite en la
  pala salía a 41 px/s y Daniel lo cazó jugando. Cualquier frenado que se
  escriba así se juzga por su velocidad límite, no por lo bien que amortigua.

- **La cuna la hace el ÁNGULO de la pala levantada, y decide dos cosas.** Con
  la pala muy empinada la bola rueda hasta el canto del eje, se cae por ahí y
  la pala la vuelve a coger: parece que bota contra la goma, y encima queda
  sin palanca, porque la velocidad que le mete la pala es ω×r. Si la bola no
  se asienta o el tiro desde la cuna no llega, mira `flipper_activo_*` antes
  que el rozamiento. Y el alcance de ese tiro lo da
  `flipper_velocidad_giro`: subirlo NO acelera el juego —está medido que la
  ventana de reacción y la duración de bola no se mueven, porque las fija la
  gravedad al caer— solo alarga lo que tú tiras.

- **`mesa.bola` NO es la bola que hay que mirar: es `bolas[0]`.** Existe porque
  con una sola bola es exactamente lo que era y así la multibola no obligó a
  reescribir la vista, el combate ni cuatrocientas pruebas. Pero con varias bolas
  en juego, la cámara quiere `bola_en_peligro()` y el que dibuja quiere `bolas`
  entera. Escribir `mesa.bola` en código nuevo que tenga que aguantar multibola
  no da ningún error: hace lo que no querías, y solo con dos bolas.

- **Todo estado que sea DE UNA BOLA vive en `Bola`, no en `Mesa`.** El
  temporizador del ball search y el "estoy dentro del girador" estaban en la
  mesa, y con dos bolas eso significa que la que estás jugando le reinicia el
  reloj a la que se ha quedado dormida en un rincón —que no se despierta nunca— y
  que la segunda bola que cruza un girador no cobra. Lo que sí es de la mesa se
  reinicia UNA vez por subpaso y antes del bucle de bolas: `flipper_atrapando` se
  reiniciaba dentro de `_colisionar`, y ahí mandaba la última bola de la lista,
  o sea que una bola volando por arriba le apagaba el aviso de atrape a la que
  estaba posada en la pala.

- **`Mesa.new()` copia los parámetros dentro de cada colisionador** en el
  constructor. Cambiar `m.p.<lo_que_sea>` DESPUÉS de crear la mesa no hace
  nada: el colisionador ya tiene su copia. Un barrido de parámetros escrito
  así mide seis veces lo mismo. Para barrer hay que tocar
  `parametros_mesa.gd` y volver a lanzar.
