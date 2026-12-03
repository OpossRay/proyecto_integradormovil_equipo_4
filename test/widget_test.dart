import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_9/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    preferences = await SharedPreferences.getInstance();
  });

  testWidgets('Muestra correctamente la pantalla principal', (tester) async {
    await tester.pumpWidget(
      MyApp(preferences: preferences, enableHardware: false),
    );

    await tester.pumpAndSettle();

    expect(find.text('Inspección360'), findsOneWidget);

    expect(find.text('Acelerómetro'), findsOneWidget);

    expect(find.text('Giroscopio'), findsOneWidget);

    expect(find.byKey(const Key('new_inspection')), findsOneWidget);
  });

  testWidgets('Abre el formulario de evidencia', (tester) async {
    await tester.pumpWidget(
      MyApp(preferences: preferences, enableHardware: false),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('new_inspection')));

    await tester.pumpAndSettle();

    expect(find.text('Registrar evidencia'), findsOneWidget);

    expect(find.text('Tomar fotografía'), findsOneWidget);

    expect(find.text('Elegir de galería'), findsOneWidget);
  });

  testWidgets('Rechaza una inspeccion sin nombre', (tester) async {
    await tester.pumpWidget(
      MyApp(preferences: preferences, enableHardware: false),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('new_inspection')));

    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('take_photo')));

    await tester.tap(find.byKey(const Key('take_photo')));

    await tester.pumpAndSettle();

    expect(find.text('Ingresa un nombre'), findsOneWidget);
  });
}
