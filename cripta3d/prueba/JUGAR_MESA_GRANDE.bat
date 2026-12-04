@echo off
rem Abre la prueba de CRIPTA sobre la MESA GRANDE (CRIPTA MAYOR). Al cerrarla (Alt+F4) saca la hoja de resultados.
rem Si Godot esta en otro sitio, pon su ruta en la variable GODOT_EXE.
rem Lo que se escriba detras se le pasa al juego:  JUGAR_MESA_GRANDE.bat -- --min-aire=10
rem (Sin bloques entre parentesis ni etiquetas a proposito: asi funciona igual
rem con finales de linea de Windows que de Unix, que es como lo guarda git.)
setlocal
set "REPO=%~dp0..\.."
if not defined GODOT_EXE set "GODOT_EXE=C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64.exe"
if not exist "%GODOT_EXE%" echo No encuentro Godot en "%GODOT_EXE%". Pon su ruta en la variable GODOT_EXE, o cambiala dentro de este fichero.
if not exist "%GODOT_EXE%" pause
if not exist "%GODOT_EXE%" exit /b 1
echo.
echo   CASCABEL - CRIPTA MAYOR - LA PRUEBA EN LA MESA GRANDE
echo   Para salir del juego: Alt+F4. Lo jugado queda guardado.
echo   Al salir se abre la hoja de resultados.
echo.
start "" /wait "%GODOT_EXE%" --path "%REPO%" res://cripta3d/grande/prueba_grande.tscn %*
call "%~dp0VER_RESULTADOS.bat"
endlocal
