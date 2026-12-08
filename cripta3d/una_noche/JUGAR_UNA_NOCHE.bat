@echo off
rem Abre UNA NOCHE, la demo del juego nuevo sobre la MESA GRANDE (CRIPTA MAYOR).
rem Si Godot esta en otro sitio, pon su ruta en la variable GODOT_EXE.
rem Lo que se escriba detras se le pasa al juego:  JUGAR_UNA_NOCHE.bat -- --persona=DANIEL
rem Los numeros de la noche estan en cripta3d\una_noche\numeros.cfg: se pueden
rem cambiar con el juego abierto y valen desde la noche siguiente.
rem (Sin bloques entre parentesis ni etiquetas a proposito: asi funciona igual
rem con finales de linea de Windows que de Unix, que es como lo guarda git.)
setlocal
set "REPO=%~dp0..\.."
if not defined GODOT_EXE set "GODOT_EXE=C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64.exe"
if not exist "%GODOT_EXE%" echo No encuentro Godot en "%GODOT_EXE%". Pon su ruta en la variable GODOT_EXE, o cambiala dentro de este fichero.
if not exist "%GODOT_EXE%" pause
if not exist "%GODOT_EXE%" exit /b 1
echo.
echo   CASCABEL - UNA NOCHE - QUE NO SE APAGUE LA VELA
echo   Para salir del juego: Alt+F4. Lo jugado queda guardado.
echo.
rem Sin esperar al juego: esta ventana negra se cierra en cuanto el juego se abre.
start "" "%GODOT_EXE%" --path "%REPO%" res://cripta3d/una_noche/una_noche.tscn %*
endlocal
