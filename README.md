# MASM DOSBox Run

Extensión de VS Code para compilar y ejecutar programas en
ensamblador 8086 (MASM) dentro de DOSBox con un solo botón.

![Demostración](img/demo.png)

## Por qué la hice

Usaba una extensión de VS Code para correr
mis programas, pero en mi equipo dejó de abrir DOSBox y fallaba a cada
rato. Terminé abriendo DOSBox a mano y escribiendo `masm`, `link` y el
nombre del programa cada vez que cambiaba algo.

Quería un botón que hiciera todo eso, pero sin esconder los pasos, para
seguir viendo qué pasa entre el `.asm` y el `.exe`.

## En qué me inspiré

- [C/C++ Compile Run](https://marketplace.visualstudio.com/items?itemName=danielpinto8zz6.c-cpp-compile-run):
  la carpeta `output/` y no recompilar si el código no cambió.
- [MASM/TASM](https://marketplace.visualstudio.com/items?itemName=xsro.masm-tasm):
  ejecutar ensamblador en DOSBox desde VS Code.

## Qué hace

- Compila, enlaza y ejecuta el `.asm` abierto.
- Muestra cada paso y se detiene si hay errores.
- No recompila si el código no cambió.
- Acepta nombres de más de 8 letras.
- Guarda el `.obj` y el `.exe` en `output/nombre_del_programa/`.

## Requisitos

- Linux (por ahora no funciona en Windows)
- DOSBox instalado

## Instalación

Descarga el `.vsix` desde Releases y ejecuta:

```
code --install-extension masm-dosbox-run-0.1.0.vsix
```

## Pendientes

- [ ] Subrayar la línea del error en el editor
- [ ] Soporte para Windows

## Créditos

- `MASM.EXE` y `LINK.EXE` vienen del repositorio
  [MS-DOS de Microsoft](https://github.com/microsoft/MS-DOS), con licencia MIT.
- Hecha con ayuda de IA (Claude). La idea y el diseño son míos.