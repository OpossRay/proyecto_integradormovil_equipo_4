import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_8/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    preferences = await SharedPreferences.getInstance();
  });

  testWidgets('La pantalla principal se construye correctamente', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(preferences: preferences));

    await tester.pumpAndSettle();

    expect(find.text('GeoPuntos'), findsOneWidget);

    expect(find.byKey(const Key('current_location_title')), findsOneWidget);

    expect(find.byKey(const Key('add_point')), findsOneWidget);

    expect(find.byKey(const Key('refresh_location')), findsOneWidget);
  });

  testWidgets('El formulario contiene los campos requeridos', (tester) async {
    await tester.pumpWidget(MyApp(preferences: preferences));

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_point')));

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('point_name')), findsOneWidget);

    expect(find.byKey(const Key('point_latitude')), findsOneWidget);

    expect(find.byKey(const Key('point_longitude')), findsOneWidget);

    expect(find.byKey(const Key('save_point')), findsOneWidget);

    expect(find.text('Cancelar'), findsOneWidget);
  });

  testWidgets('El formulario rechaza coordenadas invalidas', (tester) async {
    await tester.pumpWidget(MyApp(preferences: preferences));

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_point')));

    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('point_name')),
      'Lugar de prueba',
    );

    await tester.enterText(find.byKey(const Key('point_latitude')), '95');

    await tester.enterText(find.byKey(const Key('point_longitude')), '-90');

    await tester.tap(find.byKey(const Key('save_point')));

    await tester.pumpAndSettle();

    expect(find.text('Debe estar entre -90.0 y 90.0'), findsOneWidget);

    expect(find.byKey(const Key('point_name')), findsOneWidget);
  });
}
