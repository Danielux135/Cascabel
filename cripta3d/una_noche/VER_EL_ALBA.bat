@echo off
rem Abre UNA NOCHE para VER EL ALBA: la misma demo de JUGAR_UNA_NOCHE.bat, pero
rem con el alba en la PRIMERA hora (horas_alba = 1) en vez de en la cuarta.
rem Si Godot esta en otro sitio, pon su ruta en la variable GODOT_EXE.
rem Lo que se escriba detras se le pasa al juego, SIN poner antes los dos
rem guiones:  VER_EL_ALBA.bat --persona=DANIEL
rem
rem Como funciona: saca una COPIA de numeros.cfg en la carpeta temporal del
rem usuario (%TEMP%\numeros_alba_de_prueba.cfg) con la unica linea de horas_alba
rem cambiada a 1, y abre el juego con --numeros= apuntando a esa copia. El
rem numeros.cfg de verdad no se toca nunca, y la copia se vuelve a sacar cada vez
rem que se abre este acceso, asi que lleva siempre los numeros del dia.
rem
rem LIMITACION: con este acceso, cambiar numeros.cfg con el juego abierto NO vale.
rem El juego relee la COPIA, no el fichero de verdad: para que un cambio valga,
rem cierra el juego y vuelve a abrir este acceso.
rem
rem Lo que se juegue con este acceso se graba donde siempre (con los numeros de la
rem copia, que la hoja de resultados separa por su codigo de numeros).
rem
rem (Sin bloques entre parentesis ni etiquetas a proposito: asi funciona igual
rem con finales de linea de Windows que de Unix, que es como lo guarda git.)
setlocal
set "REPO=%~dp0..\.."
if not defined GODOT_EXE set "GODOT_EXE=C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64.exe"
if not exist "%GODOT_EXE%" echo No encuentro Godot en "%GODOT_EXE%". Pon su ruta en la variable GODOT_EXE, o cambiala dentro de este fichero.
if not exist "%GODOT_EXE%" pause
if not exist "%GODOT_EXE%" exit /b 1
set "ALBA_ORIGINAL=%~dp0numeros.cfg"
set "ALBA_COPIA=%TEMP%\numeros_alba_de_prueba.cfg"
if exist "%ALBA_COPIA%" del "%ALBA_COPIA%"
rem La copia: UTF-8 sin marca de orden de bytes (el fichero lleva tildes y comillas
rem angulares), y solo cambia la linea de horas_alba (aunque lleve espacios delante,
rem que el juego acepta; en la copia queda pegada al margen).
powershell -NoProfile -Command "$ErrorActionPreference = 'Stop'; $u = New-Object Text.UTF8Encoding($false); $t = [IO.File]::ReadAllText($env:ALBA_ORIGINAL, $u); [IO.File]::WriteAllText($env:ALBA_COPIA, [regex]::Replace($t, '(?m)^[ \t]*horas_alba[ \t]*=[^\r\n]*', 'horas_alba = 1'), $u)"
rem Si PowerShell ha fallado no se sigue, aunque quede una copia vieja de otro dia.
if errorlevel 1 echo No he podido preparar la copia de los numeros en "%ALBA_COPIA%". No abro el juego.
if errorlevel 1 pause
if errorlevel 1 exit /b 1
if not exist "%ALBA_COPIA%" echo No he podido preparar la copia de los numeros en "%ALBA_COPIA%". No abro el juego.
if not exist "%ALBA_COPIA%" pause
if not exist "%ALBA_COPIA%" exit /b 1
rem (findstr /b y no /x: con finales de linea de Unix, /x y el signo del final no encuentran nada.)
findstr /b /c:"horas_alba = 1" "%ALBA_COPIA%" >nul
if errorlevel 1 echo No encuentro la linea de horas_alba en numeros.cfg, y sin ella no puedo poner el alba en la primera hora. No abro el juego.
if errorlevel 1 echo Mira que numeros.cfg tenga, en el apartado [horas], una linea como esta: horas_alba = 4
if errorlevel 1 pause
if errorlevel 1 exit /b 1
echo.
echo   CASCABEL - UNA NOCHE - UNA NOCHE DE PRUEBA PARA VER EL ALBA
echo   Amanece al cumplir la PRIMERA hora (en la noche de verdad, mas tarde).
echo   Los numeros de verdad no se tocan: esta noche usa una copia suya.
echo   Si cambias numeros.cfg o sale un error de numeros: cierra el juego
echo   y vuelve a abrir este acceso.
echo   Para salir del juego: Alt+F4. Lo jugado queda guardado.
echo.
rem Sin esperar al juego: esta ventana negra se cierra en cuanto el juego se abre.
start "" "%GODOT_EXE%" --path "%REPO%" res://cripta3d/una_noche/una_noche.tscn -- "--numeros=%ALBA_COPIA%" %*
endlocal
