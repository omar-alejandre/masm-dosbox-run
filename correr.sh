#!/bin/bash
# Uso: correr.sh nombre_del_programa carpeta_con_masm_y_link

nombre=$1
herramientas=$2
aqui=$(dirname "$(realpath "$0")")  # carpeta donde vive este script
salida="output/$nombre"
exe="$salida/$nombre.exe"
obj="$salida/$nombre.obj"
err="$salida/$nombre.err"

if [ ! -f "$nombre.asm" ]; then
    echo "No existe $nombre.asm"
    exit 1
fi

for archivo in MASM.EXE LINK.EXE; do
    if [ ! -f "$herramientas/$archivo" ]; then
        echo "No encontre $archivo en $herramientas"
        exit 1
    fi
done

# revisa si está instalado DOSBox, que es necesario para ejecutar MASM y LINK
if ! command -v dosbox > /dev/null; then
    echo "No encontre DOSBox. Instalalo con el gestor de paquetes de tu distribucion:"
    echo
    echo "  sudo pacman -S dosbox    # Arch, CachyOS, Manjaro"
    echo "  sudo apt install dosbox  # Debian, Ubuntu, Mint"
    echo "  En otra distribucion, usa su gestor de paquetes."
    exit 1
fi

mkdir -p "$salida"
tmp=$(mktemp -d)                    # carpeta temporal, será C:

# Lee la versión que viene escrita dentro de MASM.EXE
grep -a -o "Macro Assembler Version [0-9.]*" "$herramientas/MASM.EXE" | head -1

if [ "$nombre.asm" -nt "$exe" ]; then
    echo "Hay cambios: compilando"
    rm -f "$exe" "$obj" "$err"
    cp "$nombre.asm" "$tmp/PROG.ASM"
    # Copia el .bat y cambia la palabra RUTA por la ruta real
    sed "s|RUTA|$PWD/$nombre.asm|" "$aqui/correr.bat" > "$tmp/CORRER.BAT"
    orden="correr"
else
    echo "Sin cambios: solo se ejecuta"
    cp "$exe" "$tmp/PROG.EXE"
    orden="prog.exe"
fi

dosbox -version | grep -m1 "DOSBox version" | sed 's/, /\n/'

dosbox -c "mount c \"$tmp\"" -c "mount d \"$herramientas\"" \
       -c 'set PATH=Z:\;D:\' -c "c:" -c "cls" -c "$orden" \
       > /dev/null

# Al cerrar DOSBox, guarda el resultado con su nombre completo
if [ "$orden" = "correr" ]; then
    [ -f "$tmp/PROG.OBJ" ] && mv "$tmp/PROG.OBJ" "$obj"
    [ -f "$tmp/PROG.EXE" ] && mv "$tmp/PROG.EXE" "$exe"

    # Repite aquí los pasos, con el nombre real del archivo
    echo
    echo "==============================="
    echo "Pasos para compilar el programa:"
    echo "[0] Programa: $PWD/$nombre.asm"
    echo "[1] masm $nombre.asm"
    [ -f "$tmp/MASM.TXT" ] && tr -d '\r' < "$tmp/MASM.TXT" | sed "s/^prog\.asm/$nombre.asm/"
    if [ -f "$tmp/LINK.TXT" ]; then
        echo
        echo "[2] link $nombre.obj"
        tr -d '\r' < "$tmp/LINK.TXT"
    fi
    if [ -f "$exe" ]; then
        echo "[3] $nombre.exe"
        echo
        echo "Guardado en: $PWD/$salida"
    fi

    # Si hubo errores, guárdalos para que la extensión los subraye
    if grep -qsE "(error|warning) A[0-9]+|Open procedures" "$tmp/MASM.TXT"; then
        tr -d '\r' < "$tmp/MASM.TXT" | sed "s/^prog\.asm/$nombre.asm/" > "$err"
    fi
fi
rm -rf "$tmp"