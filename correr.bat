masm prog.asm;
@if not exist prog.obj goto error
link prog.obj;
@if not exist prog.exe goto error
prog.exe
@goto fin
:error
@echo *** No compilo: revisa los errores de arriba ***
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
