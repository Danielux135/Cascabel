---
name: export-web
description: "Invariantes y trampas de Cascabel en el navegador: exportar el build web (preset Web, siempre release) y lo que en web se comporta distinto: salir del juego (VistaMesa.salir), foco y pausa (Window.has_focus), audio, OS.has_feature(\"web\"). Cárgala junto con WEB.md antes de tocar la entrada, el audio, la pantalla, el foco, la pausa o cualquier quit, antes de exportar, y antes de dar por buena en la batería una cosa que solo pasa en web. Para PUBLICAR en danielux.es, comprobar lo publicado o tocar web/pagina.html (el menú de versiones), la skill es publicar-danielux."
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
`python -m http.server`, **y el juego se abre en `/?juego`**: la dirección a
secas es el menú de versiones. Todo lo demás —tamaños, qué se excluye y por
qué, lo que falta— está en `WEB.md`.

**La página del export es una cáscara propia** (4-dic-2026), `web/pagina.html`,
puesta en el preset por `html/custom_html_shell`: la plantilla web de Godot
4.7.2 con el menú de versiones delante. Daniel: *"Si entro en
danielux.es/cascabel, quiero que ahí ya aparezca un menú donde puedo elegir qué
versión jugar"*. Sin `?juego` no se crea el motor ni se bajan el `.wasm` ni el
`.pck`. **Godot la rellena como TEXTO** —ocho marcadores `$GODOT_…`, renglón a
renglón, estén donde estén, comentarios incluidos— y si no puede leerla el
export falla. Antes de tocarla se carga `publicar-danielux` (§ El menú de
versiones) y el cambio se ensaya con su `probar_menu.mjs`, porque aquí no se
puede exportar.

**Publicado en https://danielux.es/Cascabel/?juego**; la dirección a secas es
el menú. Se actualiza A MANO con la
receta "Publicar en la web" (`.github/workflows/web.yml`), que pasa la batería
en Linux y no publica si falla. **Las órdenes exactas para lanzarla, seguirla,
comprobar lo publicado y deshacerlo están en la skill `publicar-danielux`**
(4-dic-2026), que lleva también la página de las pruebas 3D: para publicar se
carga esa, y esta se queda con lo que en un navegador se comporta distinto.

**En el equipo de Daniel no se puede exportar** (4-dic-2026): la carpeta de
plantillas, `%APPDATA%\Godot\export_templates`, está vacía. Para publicar no
hacen falta, porque exporta la receta. Para sacar un build local hay que
bajarlas (1,2 GB: se pregunta antes) o usar el equipo que las tiene (`WEB.md`).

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
