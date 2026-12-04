@echo off
rem Lee lo que el juego ha apuntado y abre la hoja de resultados en el navegador.
setlocal
set "HOJA=%~dp0..\herramientas\resultados.py"
set "PY=python"
where python >nul 2>nul
if errorlevel 1 set "PY=py"
%PY% "%HOJA%" --abrir %*
if errorlevel 1 echo No se ha podido hacer la hoja. El mensaje de arriba dice por que.
if errorlevel 1 pause
endlocal
