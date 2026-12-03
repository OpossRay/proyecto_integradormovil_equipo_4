import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/counter_provider.dart';
import '../widgets/counter_button.dart';
import '../theme/app_theme.dart';

class CounterScreen extends StatelessWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CounterProvider(),
      child: const _CounterView(),
    );
  }
}

class _CounterView extends StatelessWidget {
  const _CounterView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ejemplo guiado'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.calculate_outlined,
              size: 64,
              color: AppTheme.primary,
            ),
            const SizedBox(height: 20),
            const Text(
              'Contador con Provider',
              style: TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 16),
            Consumer<CounterProvider>(
              builder: (context, provider, child) {
                return Text(
                  '${provider.value}',
                  style: const TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            CounterButton(
              label: 'Incrementar',
              icon: Icons.add,
              onPressed: () {
                context.read<CounterProvider>().increment();
              },
            ),
            const SizedBox(height: 12),
            CounterButton(
              label: 'Reiniciar',
              icon: Icons.refresh,
              onPressed: () {
                context.read<CounterProvider>().reset();
              },
            ),
          ],
        ),
      ),
    );
  }
}
