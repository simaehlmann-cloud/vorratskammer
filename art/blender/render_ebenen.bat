@echo off
rem Baut den Vorratsraum neu auf und rendert Basis + Fuellstands-Ebenen.
rem Doppelklick genuegt. Ergebnis: Unterordner "ebenen" neben dieser Datei.
setlocal
cd /d "%~dp0"
set "BLENDER="
for /d %%D in ("%ProgramFiles%\Blender Foundation\Blender*") do set "BLENDER=%%D\blender.exe"
if not exist "%BLENDER%" (
  echo Blender wurde nicht gefunden. Bitte Pfad zu blender.exe hier eintragen.
  pause
  exit /b 1
)
echo Starte "%BLENDER%" ...
"%BLENDER%" -b --factory-startup -P build_vorratsraum.py -P render_ebenen.py -- "%~dp0ebenen" > render_log.txt 2>&1
findstr /c:"FERTIG" render_log.txt >nul && (echo Fertig! Ergebnis im Ordner "ebenen".) || (echo Fehler, siehe render_log.txt)
pause
