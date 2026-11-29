import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_9/main.dart';

void main() {
  testWidgets('La pantalla de bitácora se construye correctamente',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BitacoraApp());

    // Verifica que el título de la app aparece
    expect(find.text('Bitácora de Inspección'), findsOneWidget);

    // Verifica que los botones de cámara y galería existen
    expect(find.text('Cámara'), findsOneWidget);
    expect(find.text('Galería'), findsOneWidget);

    // Verifica que la tarjeta de evidencia se muestra
    expect(find.text('Tarjeta de Evidencia'), findsOneWidget);
  });
}