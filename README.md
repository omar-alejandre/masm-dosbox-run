# MASM DOSBox Run

Extensión de VS Code para compilar y ejecutar programas en
ensamblador 8086 (MASM) dentro de DOSBox con un solo botón.

![Demostración](img/demo.png)

## Por qué la hice

Cuando llevé ensamblador usaba la extensión
[MASM/TASM](https://marketplace.visualstudio.com/items?itemName=xsro.masm-tasm).
Me gustaba lo cómoda que era: clic derecho, **Run ASM code**, y solita
abría DOSBox con el resultado.

Pero tenía dos problemas para mí:

- No me dejaba a la mano el `.obj` y el `.exe`, y a veces el profesor
  me los pedía.
- A veces dejaba de funcionar de la nada. Entonces me
  tocaba abrir DOSBox y escribir los comandos a mano.

Ya no llevo la materia, pero me quedé con ganas de una extensión que:

- Ejecute el programa en segundos, con un botón directo en la pantalla.
- Me entregue el `.obj` y el `.exe`, porque también son útiles.
- No esconda lo que pasa por debajo: qué comandos usa DOSBox para crear
  el `.obj` y el `.exe`, y cómo se ejecuta el programa.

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
