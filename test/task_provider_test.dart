import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_7/providers/task_provider.dart';
import 'package:flutter_application_7/services/task_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late TaskProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    preferences = await SharedPreferences.getInstance();

    provider = TaskProvider(
      TaskService(preferences),
    );
  });

  tearDown(() {
    provider.dispose();
  });

  test('Registra una tarea correctamente', () async {
    await provider.add('Estudiar Flutter');

    expect(provider.tasks.length, 1);
    expect(provider.pendingCount, 1);
    expect(provider.error, isNull);
  });

  test('Rechaza tareas vacias', () async {
    await provider.add('   ');

    expect(provider.tasks.isEmpty, true);
  });

  test('Completa y desmarca una tarea', () async {
    await provider.add('Realizar practica');

    final id = provider.tasks.first.id;

    await provider.toggle(id);

    expect(provider.completedCount, 1);
    expect(provider.pendingCount, 0);

    await provider.toggle(id);

    expect(provider.completedCount, 0);
    expect(provider.pendingCount, 1);
  });

  test('Edita el titulo de una tarea', () async {
    await provider.add('Titulo anterior');

    final id = provider.tasks.first.id;

    await provider.update(id, 'Titulo actualizado');

    expect(
      provider.tasks.first.title,
      'Titulo actualizado',
    );
  });

  test('Elimina una tarea', () async {
    await provider.add('Actividad temporal');

    await provider.remove(
      provider.tasks.first.id,
    );

    expect(provider.tasks.isEmpty, true);
  });

  test('Recupera las tareas almacenadas', () async {
    await provider.add('Tarea persistente');

    await provider.toggle(
      provider.tasks.first.id,
    );

    await preferences.reload();

    final newProvider = TaskProvider(
      TaskService(preferences),
    );

    expect(newProvider.tasks.length, 1);

    expect(
      newProvider.tasks.first.title,
      'Tarea persistente',
    );

    expect(
      newProvider.tasks.first.completed,
      true,
    );

    newProvider.dispose();
  });
}
