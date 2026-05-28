import 'dart:io';

void main() async {
  print('==============================================');
  print('   AGENTE INTERACTIVO DE ENVÍO A GITHUB');
  print('==============================================\n');

  // 1. Preguntar por el link del repositorio
  stdout.write('1. Ingrese el link del nuevo repositorio (GitHub URL): ');
  String? repoUrl = stdin.readLineSync();
  if (repoUrl == null || repoUrl.isEmpty) {
    print('Error: El link del repositorio es obligatorio.');
    return;
  }

  // 2. Preguntar por el commit
  stdout.write('2. Ingrese el mensaje del commit: ');
  String? commitMessage = stdin.readLineSync();
  if (commitMessage == null || commitMessage.isEmpty) {
    commitMessage = 'Initial commit'; // Default if empty
  }

  // 3. Preguntar por la rama (default main)
  stdout.write('3. Ingrese el nombre de la rama (presione Enter para "main"): ');
  String? branchName = stdin.readLineSync();
  if (branchName == null || branchName.isEmpty) {
    branchName = 'main';
  }

  print('\nIniciando proceso de subida a GitHub...\n');

  try {
    // Paso 1: git init
    await _runCommand('git', ['init'], 'Inicializando repositorio local...');

    // Paso 2: git add .
    await _runCommand('git', ['add', '.'], 'Agregando archivos...');

    // Paso 3: git commit
    await _runCommand('git', ['commit', '-m', commitMessage], 'Creando commit...');

    // Paso 4: git branch -M branchName
    await _runCommand('git', ['branch', '-M', branchName], 'Estableciendo rama $branchName...');

    // Paso 5: git remote add origin
    // Intentamos agregar el remote, si ya existe lo actualizamos
    var resultRemote = await Process.run('git', ['remote', 'add', 'origin', repoUrl]);
    if (resultRemote.exitCode != 0) {
      print('El remote "origin" ya existe, actualizando URL...');
      await _runCommand('git', ['remote', 'set-url', 'origin', repoUrl], 'Actualizando remote origin...');
    } else {
      print('Remote "origin" agregado correctamente.');
    }

    // Paso 6: git push
    print('Subiendo archivos a GitHub (esto puede pedir credenciales)...');
    await _runCommand('git', ['push', '-u', 'origin', branchName], 'Push finalizado.');

    print('\n✅ Proyecto enviado exitosamente a GitHub!');
  } catch (e) {
    print('\n❌ Ocurrió un error durante el proceso: $e');
  }
}

Future<void> _runCommand(String command, List<String> args, String message) async {
  print('🚀 $message');
  var result = await Process.run(command, args);
  if (result.exitCode != 0) {
    print('Error ejecutando $command ${args.join(' ')}');
    print('Salida de error: ${result.stderr}');
    // No lanzamos excepcion en commit si no hay nada que commitear
    if (!(command == 'git' && args.contains('commit') && result.stdout.toString().contains('nothing to commit'))) {
       throw Exception('Fallo en el comando: $command');
    }
  }
  if (result.stdout.toString().isNotEmpty) {
    print(result.stdout);
  }
}
