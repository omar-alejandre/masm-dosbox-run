#!/bin/bash
# Uso: correr.sh nombre_del_programa carpeta_de_herramientas

nombre=$1
herramientas=$2
aqui=$(dirname "$(realpath "$0")")  # carpeta donde vive este script
salida="output/$nombre"
exe="$salida/$nombre.exe"
obj="$salida/$nombre.obj"

if [ ! -f "$nombre.asm" ]; then
    echo "No existe $nombre.asm"
    exit 1
fi

if [ ! -f "$herramientas/masm/MASM.EXE" ]; then
    echo "No encontre MASM.EXE en $herramientas/masm"
    exit 1
fi

mkdir -p "$salida"
tmp=$(mktemp -d)                    # carpeta temporal, será C:

if [ "$nombre.asm" -nt "$exe" ]; then
    echo "Hay cambios: compilando"
    rm -f "$exe" "$obj"
    cp "$nombre.asm" "$tmp/PROG.ASM"
    cp "$aqui/correr.bat" "$tmp/CORRER.BAT"
    orden="correr"
else
    echo "Sin cambios: solo se ejecuta"
    cp "$exe" "$tmp/PROG.EXE"
    orden="prog.exe"
fi

dosbox -c "mount c \"$tmp\"" -c "mount d \"$herramientas\"" \
       -c 'set PATH=Z:\;D:\MASM;D:\TASM;D:\EXTRAS' -c "c:" -c "$orden"

# Al cerrar DOSBox, guarda el resultado con su nombre completo
if [ "$orden" = "correr" ]; then
    [ -f "$tmp/PROG.OBJ" ] && mv "$tmp/PROG.OBJ" "$obj"
    [ -f "$tmp/PROG.EXE" ] && mv "$tmp/PROG.EXE" "$exe"
fi
rm -rf "$tmp"