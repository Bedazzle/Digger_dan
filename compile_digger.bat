@ECHO OFF
REM Build the Digger Dan game binary and verify it against the original tape.

if not exist recompile mkdir recompile
del recompile\dan0.bin 2>nul

REM Find SjASMPlus: %SJASMPLUS%, then PATH, then a drive-independent relative fallback
set ASM=%SJASMPLUS%
if "%ASM%"=="" for %%X in (sjasmplus.exe) do set ASM=%%~$PATH:X
if "%ASM%"=="" if exist "%~dp0..\..\..\Soft\sjasmplus-1.21.1.win\sjasmplus.exe" set ASM=%~dp0..\..\..\Soft\sjasmplus-1.21.1.win\sjasmplus.exe
if "%ASM%"=="" echo ERROR: SjASMPlus not found. Set the SJASMPLUS variable or add sjasmplus to PATH.& goto :end

"%ASM%" --syntax=abF --nologo --msg=err --sym=recompile\digger_dan.sym Digger_dan_loader.asm
if errorlevel 1 goto :end

python tools\verify_tape.py

:end
