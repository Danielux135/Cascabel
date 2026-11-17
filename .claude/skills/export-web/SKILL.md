---
name: export-web
description: "Invariantes y trampas de Cascabel en el navegador: exportar el build web (preset Web, siempre release), publicarlo en danielux.es/Cascabel, y lo que en web se comporta distinto: salir del juego (VistaMesa.salir), foco y pausa (Window.has_focus), audio, OS.has_feature(\"web\"). Cárgala junto con WEB.md antes de tocar la entrada, el audio, la pantalla, el foco, la pausa o cualquier quit, antes de exportar o publicar, y antes de dar por buena en la batería una cosa que solo pasa en web."
---

# El juego en el navegador

Texto movido LITERAL desde `CLAUDE.md` el 17-nov-2026: cada entrada conserva sus
medidas y las citas de Daniel y Fátima, que es lo que vale. Aquí no se resume.

- **Los invariantes son decisiones cerradas.** No se reabren sin que Daniel o
  Fátima lo pidan.
- **Una trampa nueva de este tema se escribe AQUÍ**, con su medida y su cita, y
  no en `CLAUDE.md`. Si es un invariante nuevo, además lleva su línea allí.
- Donde un texto diga "está en `CLAUDE.md`" o "ver Trampas", ahora es una de
  estas skills: el índice está en `CLAUDE.md`.

**`WEB.md` es la referencia entera** (tamaños, qué se excluye y por qué, lo que falta): ábrelo junto a esta skill.

## Invariante

- **SOLO `VistaMesa.salir()` SALE DEL JUEGO, y en web no sale: apaga la
  máquina.** En una página, `get_tree().quit()` no cierra nada: apaga el motor y
  deja el lienzo muerto con el último fotograma, sin un mensaje, hasta recargar.
  Esc y "Apagar..." lo pedían cada uno por su lado, y un Esc en el mapa bastaba
  para matar el juego en el navegador. La batería busca cualquier forma de
  `quit` en todo el proyecto. **Y todo lo que sea solo de web va detrás de
  `OS.has_feature("web")`: en escritorio el juego es el de siempre.** Ver
  `WEB.md`.

## Exportar y publicar

### Exportar a web

    & "<Godot console>" --headless --path <repo> --export-release "Web" <carpeta FUERA del repo>\index.html

Con el preset de `export_presets.cfg`. **Siempre release**, que en depuración
vuelven F1, F2 y F3. Hacen falta las plantillas web de la versión exacta de
Godot en `%APPDATA%\Godot\export_templates\<versión>.stable`. Se sirve con
`python -m http.server`. Todo lo demás —tamaños, qué se excluye y por qué, lo
que falta— está en `WEB.md`.

**Publicado en https://danielux.es/Cascabel/.** Se actualiza A MANO desde la
pestaña Actions → "Publicar en la web" (`.github/workflows/web.yml`), que pasa
la batería en Linux y no publica si falla.

## Trampas

### En web, `Window.has_focus()` dice siempre que sí (oct-2026)

La pausa al perder el foco se escribió preguntando `get_window().has_focus()`
cada fotograma, que es la forma de la casa (la de la música: preguntar en vez de
acordarse). La batería estaba en verde. **En el navegador no salía nunca.**
`DisplayServerWeb::window_is_focused` devuelve `true` a pelo en la 4.7.2, así que
en web esa pregunta no informa de nada. Y `NodoCursor` la usa también: en web no
sirve para saber si hay foco.

Lo que sí llega es el `blur` y el `focus` del lienzo, convertidos en
`NOTIFICATION_WM_WINDOW_FOCUS_OUT` / `_IN`, que Godot reparte por todo el árbol.
De eso vive la pausa, con una red de seguridad: cualquier tecla o clic que
llegue la quita, porque solo llegan con el lienzo enfocado.

**La regla: lo que dependa de la plataforma web se MIRA en un navegador, no se
deduce de la batería.** La batería corre en escritorio y no puede fingir
`OS.has_feature("web")`. Se ve en el build: `WEB.md` dice cómo sacarlo y
servirlo, y el panel del navegador de Claude lo abre. **Y con el panel oculto,
el navegador estrangula la pestaña a 1 fps**: ahí se puede mirar si algo está,
pero no medir cuánto tarda.
