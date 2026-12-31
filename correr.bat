@echo off
cls
echo [0] C: = tu programa, D: = MASM y LINK
echo [1] masm prog.asm;
masm prog.asm; > masm.txt
type masm.txt
if not exist prog.obj goto error
echo.
echo [2] link prog.obj;
link prog.obj; > link.txt
type link.txt
if not exist prog.exe goto error
echo [3] prog.exe
prog.exe
echo.
goto fin
:error
echo.
echo *** No compilo: revisa los errores de arriba ***
:fin

@REM @if exist output\%1\%1.obj del output\%1\%1.obj
@REM @if exist output\%1\%1.exe del output\%1\%1.exe
@REM masm %1.asm,output\%1\%1.obj;
@REM @if not exist output\%1\%1.obj goto error
@REM link output\%1\%1.obj,output\%1\%1.exe;
@REM @if not exist output\%1\%1.exe goto error
@REM output\%1\%1.exe
@REM @goto fin
@REM :error
@REM @echo *** No compilo: revisa los errores de arriba ***
@REM :fin