<h1 align="center">
  <img src="img/icono-die.png" alt="Die del Intel 8086" width="90" align="absmiddle">
  &nbsp;MASM DOSBox Run
</h1>

<p align="center">
  <img src="https://img.shields.io/badge/VS%20Code-007ACC?style=for-the-badge" alt="Extensión de VS Code">
  <img src="https://img.shields.io/badge/MASM%205.10-8B1A1A?style=for-the-badge" alt="MASM 5.10">
  <img src="https://img.shields.io/badge/Intel%208086-7A4A5A?style=for-the-badge" alt="Intel 8086">
  <img src="https://img.shields.io/badge/DOSBox%200.74--3-C9A227?style=for-the-badge&logoColor=black" alt="DOSBox 0.74-3">
  <br>
  <img src="https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black" alt="JavaScript">
  <img src="https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white" alt="Bash">
  <img src="https://img.shields.io/badge/Linux%20CachyOS-1793D1?style=for-the-badge&logo=linux&logoColor=white" alt="Linux CachyOS">
  <img src="https://img.shields.io/badge/Licencia%20MIT-D4B106?style=for-the-badge" alt="Licencia MIT">
</p>

Extensión de VS Code para compilar y ejecutar programas en
ensamblador 8086 (MASM) dentro de DOSBox con un solo botón de run.

<p align="center">
  <img src="img/demo.png" alt="Ejecución sin cambios" width="600">
</p>

## 💡 Por qué la hice

Cuando llevé ensamblador usaba la extensión
[MASM/TASM](https://marketplace.visualstudio.com/items?itemName=xsro.masm-tasm).
Me gustaba lo cómoda que era: clic derecho, **Run ASM code**, y solita
abría DOSBox con el resultado.

Pero tenía dos problemas para mí:

- No me dejaba a la mano el `.obj` y el `.exe`, y a veces el profesor
  me los pedía.
- A veces dejaba de funcionar de la nada y sin mostrar ningún error.
  Reinstalarla no servía, así que me tocaba abrir DOSBox y escribir los
  comandos a mano.

Ya no llevo la materia, pero me quedé con ganas de una extensión que:

- Ejecute el programa en segundos, con un botón directo en la pantalla.
- Me entregue el `.obj` y el `.exe`, porque también son útiles.
- No esconda lo que pasa por debajo: qué comandos usa DOSBox para crear
  el `.obj` y el `.exe`, y cómo se ejecuta el programa.

### 🔍 Qué pasaba en realidad con la extension [MASM/TASM](https://marketplace.visualstudio.com/items?itemName=xsro.masm-tasm)

Cuando ya había terminado esta extensión, encontré la causa: no era la
extensión, era **mi configuración**.

VS Code guarda los ajustes de cada extensión en un archivo aparte, el
`settings.json`. Cuando una extensión se actualiza, ese archivo no cambia:
se queda con lo que ya tenía guardado de la versión anterior.

Eso me pasó a mí: MASM/TASM se actualizó y cambió el formato de su
configuración, pero mi `settings.json` seguía con el formato viejo. La
versión nueva no lo entendía, y por eso no abría DOSBox.

Por eso reinstalarla no servía: al desinstalar una extensión, VS Code no
borra sus ajustes.

**Si te pasa lo mismo:** abre Settings, busca `masmtasm.ASM.actions`, dale
al engrane y elige **Reset Setting**. Luego recarga la ventana.

MASM/TASM ya me funciona otra vez, y es buena opción si necesitas
depurar o usar TASM.

## ✨ En qué me inspiré

- [C/C++ Compile Run](https://marketplace.visualstudio.com/items?itemName=danielpinto8zz6.c-cpp-compile-run):
  crea la carpeta `output/` y dentro pone el ejecutable, no recompilar si el código no cambió.
- [MASM/TASM](https://marketplace.visualstudio.com/items?itemName=xsro.masm-tasm):
  ejecutar ensamblador en DOSBox desde VS Code.

## ⚙️ Qué hace

- Compila, enlaza y ejecuta el `.asm` abierto.
- Muestra cada paso y se detiene si hay errores.
- No recompila si el código no cambió.
- Acepta nombres de más de 8 letras.
- Guarda el `.obj` y el `.exe` en `output/nombre_del_programa/`.

## ▶️ Cómo se usa
1. Abre un archivo `.asm`.
2. Dale al botón ▶ **Ejecutar en DOSBox**, arriba a la derecha.
3. Al cerrar DOSBox, los pasos se quedan en la terminal de VS Code:

```
Macro Assembler Version 5.10
Hay cambios: compilando
DOSBox version 0.74-3
copyright 2002-2019 DOSBox Team.

===============================
Pasos para compilar el programa:
[0] Programa: /home/omar/Documentos/ensamblador/suma.asm
[1] masm suma.asm
Microsoft (R) Macro Assembler Version 5.10
Copyright (C) Microsoft Corp 1981, 1988.  All rights reserved.

  50046 + 463327 Bytes symbol space free

      0 Warning Errors
      0 Severe  Errors

[2] link suma.obj

Microsoft (R) Overlay Linker  Version 3.65
Copyright (C) Microsoft Corp 1983-1988.  All rights reserved.

[3] suma.exe

Guardado en: /home/omar/Documentos/ensamblador/output/suma
```

### 🔄 Con cambios y sin cambios

No vuelve a compilar si no hay cambios en el programa, solo ejecuta el `.exe` que ya existe:

<table>
  <tr>
    <th>Con cambios</th>
    <th>Sin cambios</th>
  </tr>
  <tr>
    <td><img src="img/caracter.png" alt="Compilando con cambios" width="420"></td>
    <td><img src="img/sin-cambios.png" alt="Ejecución sin cambios" width="420"></td>
  </tr>
</table>

---
### ❌ Si hay un error

Al cerrar DOSBox se subraya la línea con el error. Al pasar el mouse sale
la explicación en español y, abajo, el mensaje original de MASM:

<p align="center">
  <img src="img/error.png" alt="Error subrayado y explicado en español" width="500">
</p>

> Si el error está dentro de una macro, se subraya la línea donde la
> llamas, porque así lo reporta MASM.

---
## 🔧 Usar otra versión de MASM

En Settings busca `masmDosbox` y escribe la ruta completa de una carpeta
que tenga `MASM.EXE` y `LINK.EXE`. Si la dejas vacía, se usan
los incluidos.

## 📋 Requisitos

- Linux (por ahora no funciona en Windows)
- DOSBox, instalado **con el gestor de paquetes de tu distribución**:

```
sudo pacman -S dosbox    # Arch, CachyOS, Manjaro
sudo apt install dosbox  # Debian, Ubuntu, Mint
```

Así queda en `/usr/bin`, que ya está en el `PATH`, y la extensión lo
encuentra sola. Para comprobarlo:

```
dosbox --version
```

Si te muestra la versión, ya está listo.

> Con Flatpak o Snap el comando puede ser distinto y la extensión no lo
> encontraría.

MASM y LINK ya vienen incluidos.

## 📦 Instalación

Descarga el `.vsix` desde Releases y ejecuta:

```
code --install-extension masm-dosbox-run-0.0.9.vsix
```

## 📝 Pendientes
- [ ] Soporte para Windows
- [ ] Botón para depurar el programa
- [ ] Soporte para TASM
- [ ] aclarar que se tiene que instalar Dosbox de una forma o otra

## 🙌 Créditos

- `MASM.EXE` y `LINK.EXE` vienen del repositorio
  [MS-DOS de Microsoft](https://github.com/microsoft/MS-DOS), con licencia MIT.
- Hecha con ayuda de IA (Claude). La idea y el diseño son míos.
- Foto del die (la pastilla de silicio que va dentro del chip) del Intel 8086: © Intel, publicada en su cuenta de X.
  Este proyecto no está afiliado a Intel ni respaldado por ellos.
