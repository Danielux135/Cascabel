@echo off
rem Abre UNA NOCHE para VER LAS CUATRO MEJORAS NUEVAS (cuenco, fuelle, pabilo y tres
rem golpes) desde la primera oferta: la misma demo de JUGAR_UNA_NOCHE.bat, con las
rem mejoras encendidas, las tres de siempre apagadas (braseros, lapidas y vela, para
rem que no salgan delante), sus letreros y su sonido, la pausa y el final que cuentan
rem la partida y lo que se pierde al perder la bola. SIN el libro: con el, tres de
rem las nuevas no salen hasta ganarlas con una mision (eso es JUGAR_LO_NUEVO.bat).
rem La primera oferta trae fuelle, pabilo y cuenco; los tres golpes salen en el
rem sitio del fuelle cuando ya lo llevas.
rem Si Godot esta en otro sitio, pon su ruta en la variable GODOT_EXE.
rem Lo que se escriba detras se le pasa al juego, SIN poner antes los dos
rem guiones:  VER_LAS_MEJORAS_NUEVAS.bat --persona=DANIEL
rem
rem Como funciona: saca una COPIA de numeros.cfg en la carpeta temporal del
rem usuario (%TEMP%\numeros_mejoras_nuevas.cfg) con las lineas de abajo cambiadas, y
rem abre el juego con --numeros= apuntando a esa copia. El numeros.cfg de verdad no
rem se toca nunca, y la copia se vuelve a sacar cada vez que se abre este acceso, asi
rem que lleva siempre los demas numeros como esten ese dia.
rem
rem Que lineas cambia: estan en la linea que empieza por «set "NUEVO_LINEAS=»,
rem mas abajo, como apartado.linea=valor separadas por punto y coma. Para probar
rem lo nuevo SIN una de ellas, borrala de ahi (o ponla a mano en numeros.cfg y abre
rem JUGAR_UNA_NOCHE.bat, que lee el fichero de verdad).
rem
rem LIMITACION: con este acceso, cambiar numeros.cfg con el juego abierto NO vale.
rem El juego relee la COPIA, no el fichero de verdad: para que un cambio valga,
rem cierra el juego y vuelve a abrir este acceso.
rem
rem Lo que se juegue con este acceso se graba donde siempre.
rem
rem (Sin bloques entre parentesis ni etiquetas a proposito: asi funciona igual
rem con finales de linea de Windows que de Unix, que es como lo guarda git.)
setlocal
set "REPO=%~dp0..\.."
if not defined GODOT_EXE set "GODOT_EXE=C:\Users\Daniel\Desktop\Godot\Godot_v4.7.1-stable_win64.exe"
if not exist "%GODOT_EXE%" echo No encuentro Godot en "%GODOT_EXE%". Pon su ruta en la variable GODOT_EXE, o cambiala dentro de este fichero.
if not exist "%GODOT_EXE%" pause
if not exist "%GODOT_EXE%" exit /b 1
set "NUEVO_ORIGINAL=%~dp0numeros.cfg"
set "NUEVO_COPIA=%TEMP%\numeros_mejoras_nuevas.cfg"
set "NUEVO_LINEAS=mejoras.encendidas=true;mejoras.braseros=false;mejoras.lapidas=false;mejoras.vela=false;mejoras.cuenco=true;mejoras.fuelle=true;mejoras.pabilo=true;mejoras.tres_golpes=true;mejoras.letrero=2;mejoras.se_nota=true;sonido.mejoras=true;ayuda.pausa_explica=true;fin.cuenta_mejoras=true;sala.derrame_visible=true;libro.encendido=false"
if exist "%NUEVO_COPIA%" del "%NUEVO_COPIA%"
rem La copia: UTF-8 sin marca de orden de bytes (el fichero lleva tildes y comillas
rem angulares). Cada linea de la lista se busca DENTRO DE SU APARTADO; si alguna no
rem esta en numeros.cfg, no se abre el juego (seria jugar creyendo que esta puesta).
powershell -NoProfile -Command "$ErrorActionPreference = 'Stop'; $u = New-Object Text.UTF8Encoding($false); $pon = @{}; foreach ($p in $env:NUEVO_LINEAS -split ';') { $kv = $p -split '=', 2; $pon[$kv[0].Trim()] = $kv[1].Trim() }; $l = [IO.File]::ReadAllText($env:NUEVO_ORIGINAL, $u) -split '\r?\n'; $s = ''; $hechas = @{}; for ($i = 0; $i -lt $l.Length; $i++) { if ($l[$i] -match '^[ \t]*\[([^\]]+)\]') { $s = $Matches[1] } elseif ($l[$i] -match '^[ \t]*([A-Za-z_][A-Za-z_0-9]*)[ \t]*=') { $k = $s + '.' + $Matches[1]; if ($pon.ContainsKey($k)) { $l[$i] = $Matches[1] + ' = ' + $pon[$k]; $hechas[$k] = 1 } } }; $faltan = @($pon.Keys | Where-Object { -not $hechas.ContainsKey($_) }); if ($faltan.Count -gt 0) { Write-Host ('En numeros.cfg no encuentro: ' + ($faltan -join ', ')); exit 1 }; [IO.File]::WriteAllText($env:NUEVO_COPIA, ($l -join [string][char]10), $u)"
rem Si PowerShell ha fallado no se sigue, aunque quede una copia vieja de otro dia.
if errorlevel 1 echo No he podido preparar la copia de los numeros en "%NUEVO_COPIA%". No abro el juego.
if errorlevel 1 pause
if errorlevel 1 exit /b 1
if not exist "%NUEVO_COPIA%" echo No he podido preparar la copia de los numeros en "%NUEVO_COPIA%". No abro el juego.
if not exist "%NUEVO_COPIA%" pause
if not exist "%NUEVO_COPIA%" exit /b 1
echo.
echo   CASCABEL - UNA NOCHE, para ver las cuatro mejoras nuevas
echo   Para salir del juego: Alt+F4. Lo jugado queda guardado.
echo.
rem Sin esperar al juego: esta ventana negra se cierra en cuanto el juego se abre.
start "" "%GODOT_EXE%" --path "%REPO%" res://cripta3d/una_noche/una_noche.tscn -- "--numeros=%NUEVO_COPIA%" %*
endlocal
