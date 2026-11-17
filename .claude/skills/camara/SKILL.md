---
name: camara
description: "Invariantes y trampas de Cascabel sobre la cámara de la mesa: CamaraMesa.objetivo() y avanzar(), el tope de velocidad (REGLA 5), garantías de encuadre de bola y flippers, cámara fija de la caza, multibola. Cárgala antes de tocar render/camara_mesa.gd, render/parametros_camara.gd, tests/medir_camara.gd o cualquier encuadre (ruleta en la tele, caza, planta alta), y cuando la cámara salte, pierda la bola o deje los flippers fuera de plano."
---

# Cámara

Texto movido LITERAL desde `CLAUDE.md` el 17-nov-2026: cada entrada conserva sus
medidas y las citas de Daniel y Fátima, que es lo que vale. Aquí no se resume.

- **Los invariantes son decisiones cerradas.** No se reabren sin que Daniel o
  Fátima lo pidan.
- **Una trampa nueva de este tema se escribe AQUÍ**, con su medida y su cita, y
  no en `CLAUDE.md`. Si es un invariante nuevo, además lleva su línea allí.
- Donde un texto diga "está en `CLAUDE.md`" o "ver Trampas", ahora es una de
  estas skills: el índice está en `CLAUDE.md`.

Vecinas: `cascara-texto-dibujo` (lo que se dibuja pegado al canto queda detrás de la cáscara; rejilla de píxeles) y `mesa-fisica` (`mesa.bola` no es la bola que hay que mirar).

## Invariante

- **La cámara sigue a la BOLA MÁS BAJA, y no hay zoom.** Decisión de Daniel
  (ago-2026): a la cámara se le pasa UNA bola —`Mesa.bola_en_peligro()`— y así las
  cuatro reglas y el escalado entero siguen intactos. Alejar la cámara para que
  quepan todas rompe el escalado entero del pixelart; si hace falta saber dónde
  están las otras, lo que se añade son flechas en el borde, no zoom.

## Trampas

### La cámara fija manda sobre las cuatro reglas, y hay que acordarse de soltarla (ago-2026)

Fátima: *"cuando estás en modo de caza, si ganas una reliquia, la cámara no te
lleva a la televisión, y no se ve lo que ganas"*. `objetivo_completo` deja que la
banda de la caza gane a todo —y tiene que hacerlo, o la planta alta se sale de
plano en cuanto la bola baja al embudo—, así que la ruleta pedía el ancla de
abajo y no la escuchaba nadie: **la tele giraba 643 px por debajo de lo que se
estaba viendo.**

**La regla: cualquier momento que necesite su propio encuadre suelta la banda al
entrar y la vuelve a poner al salir, y eso es de la VISTA, no de la cámara.** La
cámara no sabe si se está jugando; sabe encuadrar. Y "al salir" tiene su propio
caso: la ruleta congela la simulación, así que se sale de ella con la bola
todavía arriba y el reloj del bonus corriendo — dejarla suelta devolvería la
cámara a la bola justo cuando la caza sigue.

**Y su gemela, que es la misma avería por el otro lado:** el estado de la caza
vivía en la mesa y **no se cerraba al servir bola nueva**, así que pasarse la
pantalla dentro de la caza lo colaba entero en el combate siguiente. Medido:
**20,0 s jugando la planta baja con la cámara clavada arriba** — *"se juega pero
no se ve"*. Es la misma familia que *"los estados no cruzan de un combate a
otro"*: lo que es de la bola que se acabó no puede seguir puesto cuando entra la
siguiente. Y no basta con apagar el booleano — **hay que AVISAR**, porque quien
suelta la cámara es la señal.

## Más trampas, una por viñeta

- **EL OBJETIVO DE LA CÁMARA TIENE QUE SER CONTINUO, Y ESO MANDA SOBRE TODO LO
  DEMÁS.** Un objetivo que salta no se puede suavizar sin perder la garantía: o
  llega a tiempo dando un corte, o va suave y se pierde el flipper. Por eso
  `tiempo_anticipacion` está en 0: el suelo garantizado dependía de `vy`, y `vy`
  salta entera en cada salida de rampa. Lo que se deja de pagar en predicción se
  paga en `margen_debajo_bola`, que depende solo de la posición. **Y lo que se
  nota no es el salto, es la ACELERACIÓN** — se midió el salto dos veces, se
  arregló dos veces, y hasta que no se midió la aceleración no se encontró.

- **Toda garantía dura de la cámara tiene que pasar por el tope de velocidad.**
  `CamaraMesa.avanzar` acaba con un `move_toward` desde donde estaba: eso es la
  REGLA 5 y va LA ÚLTIMA de todas a propósito. Escrita regla a regla, el
  suavizado y la garantía se suman y entre las dos se saltan el tope. Las
  garantías siguen mandando sobre el objetivo —eso no cambia—, pero llegan
  moviéndose. Sin esto, el suelo garantizado depende de `vy`, `vy` cambia de
  golpe en cada salida de rampa, y la cámara daba saltos de 113 px medidos.

- **La cámara va en `_physics_process`**, pegada a la simulación. En
  `_process` se queda un fotograma por detrás y a 720 px/s eso pierde la
  bola. Y una sola llamada: ya se duplicó una vez.

- **Comprobar la función PURA no comprueba el estado que se VE.** La batería
  probaba `CamaraMesa.objetivo()` —las cuatro reglas, una por una, todas en
  verde— y nadie miraba dónde acaba `y_actual`, que es lo único que se dibuja.
  Debajo vivían dos averías a la vez y las dos las cazó Fátima jugando: la zona
  muerta estaba escrita como DESTINO en vez de como disparador, así que la
  cámara se quedaba parada a 45 px del ancla **para siempre** y los últimos
  45 px de mesa —los del drenaje— no se veían nunca; y la garantía dura
  prometía que la BOLA estuviera en pantalla, cosa que se cumple dejándola
  pegada al canto de abajo con nada debajo, así que **el 57 % de los fotogramas
  con la bola bajo la línea de seguridad no tenían la punta del flipper en
  plano**, y a 1900 px/s el borde se quedaba 456 px por encima de ella. **Una
  función pura dice lo que el sistema QUIERE; el estado dice lo que hace.** Si
  hay un `objetivo()` y un `avanzar()`, hay que probar los dos.

- **Un adelanto de cámara medido en píxeles miente a alta velocidad.** 110 px
  fijos son 366 ms a 300 px/s y 58 ms a 1900: la cámara enseñaba el sitio donde
  la bola ya estaba. El adelanto de una cosa que se mueve se mide en SEGUNDOS y
  se multiplica por la velocidad. Y el techo no lo pone el gusto, lo pone la
  ventana: con 540 px de alto, pasar de 0,18 s mete a la bola rápida detrás de
  la barra de título en la bajada.

- **Cuando dos garantías de encuadre no caben, hay que decidir cuál manda y
  escribirlo.** "La bola visible" y "los flippers visibles" no caben las dos en
  540 px con la bola a media mesa: son 540 px de separación y el marco se come
  40. Manda ver dónde CAE la bola —el orden de los recortes en `avanzar` es esa
  decisión, y por eso la garantía de abajo va después de la de arriba—, y la de
  arriba se conserva porque está medido que con estos números no llegan a
  pelearse: lo más arriba que sale la bola son 48 px de pantalla contra los 24
  que mide el marco.
