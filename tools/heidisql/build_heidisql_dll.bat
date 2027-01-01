@echo off
setlocal
call E:/RS132/bin/rsvars.bat
set "ROOT=%~dp0"
set "PATH=C:/Program Files (x86)/Windows Kits/10/bin/10.0.26100.0/x64;%PATH%"

set "OUTDIR=%TEMP%\heidi_dll_build\b%RANDOM%%RANDOM%"
if not exist "%OUTDIR%" mkdir "%OUTDIR%"

set "DEST=%ROOT%..\..\bin\Win64\Release\plugins\heidisql"
for %%I in ("%DEST%") do set "DEST=%%~fI"
if not exist "%DEST%" mkdir "%DEST%"

cd /d "%ROOT%packages\Delphi13.2"
dcc64.exe -$W+ --no-config -Q -TX.dll -I"%ROOT%source" -LE"%OUTDIR%" -LN"%OUTDIR%" -N0"%OUTDIR%" -NS"Vcl;System;Winapi;System.Win;Data;" -R"%ROOT%components\synedit\Source;%ROOT%components\virtualtreeview\Source" -U"E:/RS132/lib/win64/release;%ROOT%components/virtualtreeview/Source;%ROOT%components/synedit/Source;%ROOT%source/detours/Source;%ROOT%source/vcl-styles-utils;%ROOT%source/sizegrip" -GD --high-entropy-va:off -W-SYMBOL_PLATFORM -W-UNIT_PLATFORM -W-DUPLICATE_CTOR_DTOR -B -E"%OUTDIR%" heidisql_dll.dpr
if errorlevel 1 (echo Build failed & exit /b 1)
copy /y "%OUTDIR%\heidisql_dll.dll" "%DEST%\heidisql.dll" >nul
if errorlevel 1 (echo Copy failed & exit /b 1)
echo Build succeeded: %DEST%\heidisql.dll
exit /b 0
