# ESTADO.md — CASCABEL

Estado vivo. Se lee al empezar la sesión y se actualiza al terminarla.

**Regla de tamaño: una pantalla.** Dónde estamos, qué es lo siguiente y qué hay
que probar. Al cerrar sesión, lo que desplaces de aquí va tal cual al principio
de `HISTORIAL.md`; una trampa va a su skill y un invariante, a `CLAUDE.md`.

## Dónde estamos (4-dic-2026)

- **Batería 647/647** en Windows. Primero `--import` y luego la batería; los
  comandos están en `CLAUDE.md`.
- **Se juega en el navegador.** https://danielux.es/Cascabel/ es desde el 4-dic
  un **menú de versiones** (vale `cascabel`, `CASCABEL`…); el juego, el del
  19-oct, está en `…/Cascabel/?juego`. Skill `publicar-danielux` y `WEB.md`; en
  `HISTORIAL.md`, las dos secciones del 4-dic-2026.
- **La mesa tiene dos plantas y las dos son mesas.** La alta está rehecha (tanda
  0i), con salvabolas y palas de 54: la caza es un bonus. La captura está
  diseñada en `CAZA.md` y sin construir.
- **Todas las rampas que suben se pueden fallar**, con su barra de carga (0k).
- **El juego tiene música** (0m): ocho piezas que hoy suenan como bucles. **El
  23-ago cambió el planteamiento: listas de canciones encadenadas.** Los
  dieciocho prompts están en `assets/prompts_musica.md` §12, sin generar, y
  `NodoMusica` no se ha tocado.
- **El juego sabe pasar fotogramas** (tanda 7): `cr_brasa` y `cr_calavera`
  animadas. Faltan siete criaturas.
- **Las instrucciones se adelgazaron el 17-nov**: `CLAUDE.md` lleva las reglas y
  un índice, las trampas viven en `.claude/skills/` y el detalle de cada tanda,
  en `HISTORIAL.md`.

## Lo siguiente

1. **Web:** medir el rendimiento con el navegador a la vista.
2. **Música**, en el orden de `prompts_musica.md` §5: una de combate hasta que
   el timbre valga → Persona → las otras tres → el reproductor de la cáscara.
3. **Dos decisiones de Daniel y Fátima que tienen tandas paradas:** ¿se abre el
   suelo entre plantas? (`CAZA.md` §9.2, tanda 0i-D) y ¿cada cuánto se abre la
   caza? (el 3 % de entrada al umbral, `CAZA.md` §7, tanda 0j).
4. **La captura** (tanda 0k: bichos en la arena), después de esas dos.
5. Lo que falta de audio (0m-2), la **Fase 6** (comportamientos de enemigo) y el
   rebalance que va detrás.

La lista entera, con el porqué de cada puesto y el modelo de cada tanda, está en
`HISTORIAL.md` § Siguiente. El orden lo manda `PROPÓSITO.md` §11.

## Que prueben Daniel y Fátima

Prueban los dos y cualquiera de los dos puede cerrar una pregunta. Aquí va qué
familias hay abiertas; cada pregunta entera, con su mando, está en
`HISTORIAL.md` § Que prueben Daniel y Fátima (las de la web, en § La dirección
ya no distingue mayúsculas, § El menú de versiones y § Jugarlo en el navegador).

| Preguntas | De qué | Cómo se prueba |
|---|---|---|
| Web | el menú de versiones (¿se lee?, ¿se elige bien?, ¿gusta?), entrando también por `danielux.es/cascabel`; el arranque suena con el primer clic; un combate entero; Esc, "Apagar..." y clic fuera | en el navegador |
| U1-U10 | música: encadenado, mezcla, cruce de 0,8 s, arranque, `tilt` | de oído, y generando |
| P1-P6 | planta alta, segunda vuelta con salvabolas y palas de 54 | F1 y luego F3 |
| A1-A4 | el retrato animado de la preparación | mirando |
| S1-S4 | caída, rampa fallada y `flipper_golpeado`, que sigue muda | de oído |
| C1-C4, M0-M5 | capas de altura y multibola | F1 y luego F3 o F2 |
| N1-N8, R1-R4, M2-M8 | cáscara, rebalance y textos | jugando un run |

## Dónde está lo demás en `HISTORIAL.md`

Una sección por tanda, con su fecha, y al final las que eran de consulta:
**Hecho**, **Diales vivos**, **Mediciones** y **Abierto** (deuda y decisiones
pendientes).
