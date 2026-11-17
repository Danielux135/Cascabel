---
name: sesion-remota
description: "Cómo trabajar en Cascabel desde una sesión remota o una caja Linux: lanzar Godot CON VENTANA con Xvfb para mirar el juego y sacar capturas, llevar el repo en dos tar por el bridge, reimportar, los 20 fallos sin assets/, no descomprimir nada dentro del repo, y rtk. Cárgala al empezar cualquier sesión que no corra en el Windows de Daniel (nube, bridge, CI), antes de mover ficheros entre la caja y el repo, y cuando haga falta MIRAR algo visual en vez de deducirlo."
---

# Sesión remota: mirar el juego desde una caja

Texto movido LITERAL desde `CLAUDE.md` el 17-nov-2026: cada entrada conserva sus
medidas y las citas de Daniel y Fátima, que es lo que vale. Aquí no se resume.

- **Una trampa nueva de este tema se escribe AQUÍ**, con su medida y su cita, y
  no en `CLAUDE.md`. Si es un invariante nuevo, además lleva su línea allí.
- Donde un texto diga "está en `CLAUDE.md`" o "ver Trampas", ahora es una de
  estas skills: el índice está en `CLAUDE.md`.

Vecina: `export-web` (lo que depende del navegador se mira en un navegador).

## Lanzar el juego con ventana y llevar el repo

### En una sesión remota se puede lanzar el juego CON VENTANA

No solo los medidores sin `render/`. Con un display virtual, Godot abre la
ventana de verdad, se le mandan teclas y se guardan capturas, así que **se
puede MIRAR el juego en vez de imaginárselo**:

    curl -sSL -o g.zip https://github.com/godotengine/godot/releases/download/4.7.1-stable/Godot_v4.7.1-stable_linux.x86_64.zip
    unzip -q g.zip && chmod +x Godot_v4.7.1-stable_linux.x86_64
    Xvfb :99 -screen 0 1920x1080x24 &
    DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1 ./Godot_v4.7.1-stable_linux.x86_64 \
        --path <copia> --display-driver x11 --rendering-driver opengl3 --windowed

Para conducirlo se mete un autoload de usar y tirar que lea un guion de
`OS.get_environment`, mande las teclas con `Input.parse_input_event` y guarde
`get_viewport().get_texture().get_image().save_png(...)`. **Ese autoload no va
al repo**: se pone en la copia de la caja y se borra. El audio no arranca (no
hay tarjeta) y avisa; da igual.

Esto es lo que cazó el halo de magenta y el reloj cortado, y ninguno de los
dos salía en la batería. **Lo visual se mira, no se deduce.**

**Y para llevar el repo a la caja, un tar, no cincuenta ficheros.** El bridge
sube 50 ficheros por llamada y el repo tiene 600, así que lo que se hace es
comprimirlo EN la carpeta del escritorio, subir el `.tgz` y descomprimirlo en la
caja. Dos paquetes, porque el código pesa 300 KB y los assets 1,4 MB:

    tar czf caja_fuente.tgz --exclude='*.uid' project.godot icon.svg icon.svg.import \
        sim render tests data *.md
    tar czf caja_assets.tgz assets

Los `.uid` sobran: Godot los regenera con `--import`, que hay que lanzar en la
caja de todos modos y **también después de crear una clase nueva**, o `Parse
Error: Could not find type "..."`. Ojo con el sitio de los dos `.tgz`: nada se
descomprime dentro del repo (ver Trampas), y como el bridge no puede borrar, al
acabar se mueven a `_to_delete/`.

**Sin `assets/` la batería da 20 fallos que no son fallos** —todos "no existe tal
PNG"—, así que si lo que se toca es física, con el paquete de código basta; si se
toca cualquier cosa que dibuje, hay que subir los dos y entonces sale 499/499.

## Trampas

- **NADA se descomprime dentro del repo, ni en una carpeta que se llame
  `_to_delete`.** Godot escanea el proyecto ENTERO: una copia de
  `render/nodo_cascara.gd` en cualquier subcarpeta le da "Class NodoCascara
  hides a global script class" y llena el editor de errores rojos que no tienen
  nada que ver con el código. Pasó al traer los parches de una sesión remota:
  el bridge del escritorio no puede borrar ficheros —`rm` da "Operation not
  permitted"—, así que lo que entra ahí se queda. El apaño, si ya está dentro,
  es un fichero vacío `.gdignore` en la carpeta: Godot se salta el directorio
  entero. Comprobado mirando `.godot/global_script_class_cache.cfg`. Pero el
  sitio de un fichero de paso es FUERA del repo, y si no hay fuera, se copia
  encima directamente sin descomprimir a un lado.

## `rtk`

- **`rtk` (Rust Token Killer) siempre que se pueda.** Es un programa de
  consola instalado en el cmd/PowerShell de Daniel que recorta el contexto
  antes de mandarlo. Se usa para leer código y ficheros grandes en vez de
  volcarlos enteros. **Ojo:** desde un sandbox en la nube no se alcanza —el
  bridge da una VM Linux, no la consola de Windows—, así que en una sesión
  remota se trabaja sin él y se dice. En sesión local, con él.
  *(Pendiente: anotar aquí el comando exacto y los flags cuando Daniel los
  pase.)*
