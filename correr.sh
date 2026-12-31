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

# Lee la versión que viene escrita dentro de MASM.EXE
grep -a -o "Macro Assembler Version [0-9.]*" "$herramientas/masm/MASM.EXE" | head -1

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
       -c 'set PATH=Z:\;D:\MASM;D:\TASM;D:\EXTRAS' -c "c:" -c "cls" -c "$orden" \
        2>&1 | grep --line-buffered -vE "^(SHELL|ALSA|MIDI|CONFIG):"

# Al cerrar DOSBox, guarda el resultado con su nombre completo
if [ "$orden" = "correr" ]; then
    [ -f "$tmp/PROG.OBJ" ] && mv "$tmp/PROG.OBJ" "$obj"
    [ -f "$tmp/PROG.EXE" ] && mv "$tmp/PROG.EXE" "$exe"

    # Repite aquí los pasos, con el nombre real del archivo
    echo "Pasos para compilar el programa:"
    echo "[1] masm $nombre.asm"
    [ -f "$tmp/MASM.TXT" ] && tr -d '\r' < "$tmp/MASM.TXT" | sed "s/^prog\.asm/$nombre.asm/"
    if [ -f "$tmp/LINK.TXT" ]; then
        echo
        echo "[2] link $nombre.obj"
        tr -d '\r' < "$tmp/LINK.TXT"
    fi
fi
rm -rf "$tmp"