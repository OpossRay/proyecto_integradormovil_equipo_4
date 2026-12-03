import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_7/providers/counter_provider.dart';

void main() {
  test('Incrementa correctamente el contador', () {
    final provider = CounterProvider();

    provider.increment();
    provider.increment();

    expect(provider.value, 2);

    provider.dispose();
  });

  test('Reinicia correctamente el contador', () {
    final provider = CounterProvider();

    provider.increment();
    provider.reset();

    expect(provider.value, 0);

    provider.dispose();
  });
}
