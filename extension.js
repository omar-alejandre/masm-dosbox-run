const vscode = require('vscode');
const path = require('path');

function activate(context) {
  const comando = vscode.commands.registerCommand('masmDosbox.correr', async () => {
    const editor = vscode.window.activeTextEditor;
    if (!editor) return;

	// Usa la ruta de la configuración; si está vacía, las incluidas
    const config = vscode.workspace.getConfiguration('masmDosbox').get('herramientas');
    const herramientas = config || path.join(context.extensionPath, 'herramientas');

    // Guarda solo si hay cambios
    if (editor.document.isDirty) await editor.document.save();

    // De /home/omar/.../suma.asm saca la carpeta y "suma"
    const archivo = editor.document.fileName;
    const carpeta = path.dirname(archivo);
    const nombre = path.basename(archivo, '.asm');

    // correr.sh ahora vive dentro de la extensión
    const script = path.join(context.extensionPath, 'correr.sh');

    const terminal = vscode.window.createTerminal({ name: 'DOSBox', cwd: carpeta });
    terminal.show();
    terminal.sendText(`bash "${script}" "${nombre}" "${herramientas}"`);
  });
  context.subscriptions.push(comando);
}

module.exports = { activate };