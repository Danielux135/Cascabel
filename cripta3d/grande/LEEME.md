# La mesa grande: CRIPTA MAYOR

Es un **intento** de mesa grande y con muchas piezas, para que Daniel y Fátima
digan jugando si va por ahí. Va aparte: la CRIPTA de siempre (la medida, la de la
prueba de siempre) no se toca.

## Cómo se juega

- **La prueba de manos** sobre la mesa grande (A MI AIRE, APUNTAR CONTRA APORREAR,
  LA NOCHE, y graba lo que pasa): doble clic en
  `cripta3d/prueba/JUGAR_MESA_GRANDE.bat`. Al cerrar (Alt + F4) se abre la hoja de
  resultados. Los ficheros llevan `# mesa=grande`, así que la hoja no los mezcla
  con los de la mesa de siempre.
- **Solo la mesa**, con sus criaturas, sin grabar nada (desde PowerShell):

      & "C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64.exe" --path C:\dev\tilt-os-3d res://cripta3d/grande/cripta_grande.tscn

  Detrás de `--` van las opciones de siempre (`--piloto` juega solo) y
  `--vista=abside`, que arranca con la vista fija del ábside.
- **En el navegador** (desde el 4-dic), sin instalar nada:
  **https://danielux.es/cascabel-3d/?mesa=grande**. Es solo la mesa con sus
  criaturas: la prueba de manos no va, porque guarda en disco y una página no
  puede. La primera vez tarda unos 50 s en dejar jugar (medio minuto largo de
  telón, «PREPARANDO LA CRIPTA MAYOR»); luego juega sola hasta el primer clic o
  la primera tecla. Lo medido está en `WEB.md` («LA MESA GRANDE EN LA WEB»).

**Teclas**: las de siempre. A / D (o las flechas) las palas: **cada tecla mueve
todas las palas de su lado**, las de la nave, la del coro y las del ábside.
ESPACIO lanza. C cambia de cámara (detrás de CRIATURA viene **ÁBSIDE**, la sala de
arriba entera y quieta). H, el panel de ayuda con las cuentas de cada pieza.

## Qué tiene

**Dos plantas.** No se comunican por gravedad: se sube por raíl y se baja por los
sumideros.

- **EL ÁBSIDE** (arriba, nueva): dos palas cortas, sin outlanes ni gomas (solo se
  sale por el hueco del medio, que baja a la nave: arriba la bola no se pierde); los **INCENSARIOS** (tres bumpers); los
  **EXVOTOS** (tres dianas en la pared izquierda); el **TORNO DEL ÁBSIDE**; el
  **ALTAR**, una isla alta a la derecha a la que se sube por su raíl, con el
  **RELICARIO** (un platillo) encima.
- **LA NAVE** (abajo): la mesa de siempre, pieza por pieza.
- **El recorrido**: el saque (CAMPANARIO) sube por fuera de la banda derecha y deja
  la bola arriba. Lo que cae entre las palas del ábside rueda a un rincón y baja
  por un **SUMIDERO**, y los dos la devuelven a una pala de la nave, siempre
  igual: el izquierdo corre bajo el suelo y la deja en el carril de la **pala
  izquierda** (sale a los 0,7 s; con la pala mantenida se queda acunada); el
  derecho la saca sobre el **CORO** y baja por la ESCALERA a la pala derecha. Sin
  tocar nada, la bola se va por el centro. Abajo, la **ESCALINATA**, por el
  centro, vuelve a subir.
- **La cámara** sigue a la bola: con la bola arriba enseña el ábside entero con sus
  palas abajo, como las de la nave; al subir o al bajar hace el viaje; con la bola
  en la nave es exactamente la de siempre.

## El plano

Se rehace desde la mesa de verdad (no se dibuja a mano), con dos órdenes:

    python cripta3d/herramientas/godot3d.py guion res://cripta3d/grande/volcar_mesa.gd --tiempo 60 --lineas 10 -- --salida=C:/ruta/mesa.json
    python -I -B cripta3d/grande/plano.py C:/ruta/mesa.json C:/ruta/plano.png

La carpeta de salida va fuera del repo.

## Sin terminar o sin decidir

- **Lo que pagan las piezas nuevas está puesto a ojo**: ESCALINATA 1.500, ALTAR
  1.200 (como TOBOGÁN), RELICARIO 5.000 (como el SARCÓFAGO), INCENSARIOS y EXVOTOS
  como BRASEROS y LÁPIDAS. Los sumideros no pagan: solo avisan a dónde bajan.
- **En LA NOCHE el RELICARIO paga hoy igual que el SARCÓFAGO** y comparte con él la
  cuenta de visitas (cada visita vale la mitad). ESCALINATA y ALTAR cargan la
  campana como cualquier raíl, pero no la tocan (solo GALERÍA, TOBOGÁN, CORO y
  CATACUMBA).
- La geometría se sigue afinando midiendo (sobre todo el ALTAR).
- Las demás cámaras (RASANTE, CENITAL, CORO, PLAZA) son las de la mesa de siempre:
  no saben del ábside.
- En mitad del viaje de la cámara entre plantas la campana mayor pasa por delante
  un momento (cuelga entre las dos tomas).
- **En LA NOCHE de esta mesa el jugador automático aguanta mucho más que en la de
  siempre, y llega a ganarla solo.** Con la mesa como queda, una noche sin manos
  vio el ALBA a los 10,2 minutos y la vela aguantó 14,5; en la mesa de siempre,
  tres noches sin manos se quedaron en 1, 2 y 3 horas (de 6 a 8 minutos). Es una
  sola noche y de una a otra cambian mucho (otra, antes de los últimos arreglos,
  pasó de 12 minutos con solo 3 horas), pero la vela está calculada para la mesa
  de siempre y aquí la bola se pierde mucho menos (1,9 por minuto contra 4,9). La
  campana tocó cada 31 s de mediana (contra cada 20 s). Si la noche de esta mesa
  tiene que costar más, se decide jugando. Aquí el menú dice «más de 10 minutos».
- **La bola dura casi el triple que en la mesa de siempre** (28 s de mediana
  contra 10 con el mismo jugador automático) y el ÁBSIDE se lleva más de la mitad
  de ese tiempo. Por bola, la nave se juega igual que antes; el ábside va encima.
  Caerse del ábside no cuesta nada a quien sepa acunar la bola. Si eso es bueno
  o es demasiado, se decide jugando.
- **Fallar la ESCALINATA devuelve la bola muy deprisa** a la pala izquierda de la
  nave (1.100–1.350 px/s en un cuarto de segundo), y fallar el ALTAR la deja en
  la punta de una pala del ábside. Son tacto: sin tocar hasta que se jueguen.
- La ESCALINATA cruza a la vista el hueco entre las palas del ábside.
- Con dos bolas a la vez arriba no se ha probado nada.
- **En el navegador nadie la ha jugado con las manos ni la ha oído**: se ha
  comprobado que arranca, que no da errores y que se ve (Chrome sin ventana,
  4-dic). Lo que queda apuntado de esa comprobación está en `ESTADO.md`
  («ERRORES APUNTADOS»).
