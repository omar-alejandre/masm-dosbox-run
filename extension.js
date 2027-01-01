const vscode = require('vscode');
const path = require('path');
const fs = require('fs');

function activate(context) {
  // Aquí se guardan los subrayados que se ven en el editor
  const errores = vscode.languages.createDiagnosticCollection('masm');
  context.subscriptions.push(errores);

  // Muestra abajo qué MASM se está usando; al darle clic abre su opción
  const barra = vscode.window.createStatusBarItem(vscode.StatusBarAlignment.Left);
  barra.command = {
    title: 'Cambiar MASM',
    command: 'workbench.action.openSettings',
    arguments: ['masmDosbox']
  };
  const actualizarBarra = () => {
    const editor = vscode.window.activeTextEditor;
    if (!editor || !editor.document.fileName.endsWith('.asm')) return barra.hide();
    const carpeta = carpetaMasm(context);
    barra.text = `$(chip) ${versionMasm(carpeta)}`;
    barra.tooltip = `MASM DOSBox Run usa: ${carpeta}`;
    barra.show();
  };
  actualizarBarra();
  context.subscriptions.push(
    barra,
    vscode.window.onDidChangeActiveTextEditor(actualizarBarra),
    vscode.workspace.onDidChangeConfiguration(actualizarBarra)
  );

  const comando = vscode.commands.registerCommand('masmDosbox.correr', async () => {
    const editor = vscode.window.activeTextEditor;
    if (!editor) return;
    const documento = editor.document;

    const herramientas = carpetaMasm(context);

    // Guarda solo si hay cambios
    if (documento.isDirty) await documento.save();

    // De /home/omar/.../suma.asm saca la carpeta y "suma"
    const archivo = documento.fileName;
    const carpeta = path.dirname(archivo);
    const nombre = path.basename(archivo, '.asm');

    // Quita los subrayados anteriores y espera a que correr.sh cree el .err
    const archivoErr = path.join(carpeta, 'output', nombre, `${nombre}.err`);
    errores.delete(documento.uri);
    fs.unwatchFile(archivoErr);
    fs.watchFile(archivoErr, { interval: 500 }, () => {
      if (!fs.existsSync(archivoErr)) return;
      errores.set(documento.uri, leerErrores(archivoErr, documento));
    });

    // correr.sh ahora vive dentro de la extensión
    const script = path.join(context.extensionPath, 'correr.sh');

    const terminal = vscode.window.createTerminal({ name: 'DOSBox', cwd: carpeta });
    terminal.show();
    terminal.sendText(`bash "${script}" "${nombre}" "${herramientas}"`);
  });
  context.subscriptions.push(comando);
}

// Usa la ruta de la configuración; si está vacía, la incluida
function carpetaMasm(context) {
  const config = vscode.workspace.getConfiguration('masmDosbox').get('herramientas');
  return config || path.join(context.extensionPath, 'herramientas', 'masm');
}

// Lee la versión que viene escrita dentro de MASM.EXE
function versionMasm(carpeta) {
  try {
    const contenido = fs.readFileSync(path.join(carpeta, 'MASM.EXE'), 'latin1');
    const version = contenido.match(/Macro Assembler Version ([0-9.]+)/);
    return version ? `MASM ${version[1]}` : 'MASM';
  } catch {
    return 'MASM no encontrado';
  }
}

// Mensajes de MASM más comunes, por su código
const TRADUCCIONES = {
  A2000: 'Bloque mal cerrado: revisa que cada proc tenga su endp',
  A2004: 'Este nombre ya estaba definido',
  A2005: 'Este nombre está definido más de una vez',
  A2006: 'Error de fase: casi siempre lo causa otro error, corrige primero los demás',
  A2009: 'Esta variable o etiqueta no existe',
  A2026: 'Usas un nombre que está definido más de una vez',
  A2048: 'Entre corchetes solo pueden ir BX, BP, SI o DI',
  A2050: 'El valor no cabe en ese tamaño',
  A2053: 'El salto queda demasiado lejos',
  A2056: 'Aquí no se puede usar un número directo',
  A2058: 'Aquí no se puede usar un registro de 8 bits',
  A2112: 'La línea está incompleta',
  A4031: 'Los tamaños no coinciden (8 y 16 bits)',
  'Expected: instruction, directive, or label': 'No es una instrucción válida: revisa que esté bien escrita',
  'Expected: comma': 'Falta una coma',
};

// Pone la traducción y abajo el mensaje original; si no hay, deja el original
function traducir(codigo, mensaje) {
  const texto = TRADUCCIONES[mensaje] || TRADUCCIONES[codigo];
  return texto ? `${texto}\nMASM: ${mensaje}` : mensaje;
}

// Convierte cada línea "suma.asm(12): error A2105: mensaje" en un subrayado
function leerErrores(archivoErr, documento) {
  const lista = [];
  const abiertos = new Set();
  for (const texto of fs.readFileSync(archivoErr, 'latin1').split('\n')) {
    // "Open procedures: MAIN" no trae línea: busca dónde está "main proc"
    const abierto = texto.match(/^Open procedures: (\w+)/);
    if (abierto && !abiertos.has(abierto[1])) {
      abiertos.add(abierto[1]);    // MASM lo repite dos veces
      const buscar = new RegExp(`^\\s*${abierto[1]}\\s+proc\\b`, 'i');
      for (let i = 0; i < documento.lineCount; i++) {
        if (!buscar.test(documento.lineAt(i).text)) continue;
        const aviso = new vscode.Diagnostic(
          documento.lineAt(i).range,
          `Falta cerrar el procedimiento con "${abierto[1].toLowerCase()} endp" antes del "end"`,
          vscode.DiagnosticSeverity.Error
        );
        aviso.source = 'MASM';
        lista.push(aviso);
        break;
      }
    }

    const partes = texto.match(/\((\d+)\): (error|warning) (A\d+): (.*)/);
    if (!partes) continue;

    // MASM cuenta desde 1 y VS Code desde 0
    const numero = Math.min(Number(partes[1]) - 1, documento.lineCount - 1);
    const linea = documento.lineAt(numero);
    const rango = new vscode.Range(
      numero, linea.firstNonWhitespaceCharacterIndex,
      numero, linea.text.length
    );
    const tipo = partes[2] === 'error'
      ? vscode.DiagnosticSeverity.Error
      : vscode.DiagnosticSeverity.Warning;

    const aviso = new vscode.Diagnostic(rango, traducir(partes[3], partes[4].trim()), tipo);
    aviso.source = 'MASM';
    aviso.code = partes[3];
    lista.push(aviso);
  }
  return lista;
}

module.exports = { activate };