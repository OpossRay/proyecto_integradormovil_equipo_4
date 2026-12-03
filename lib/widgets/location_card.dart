import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/location_provider.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';

class LocationCard extends StatelessWidget {
  const LocationCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LocationProvider>();
    final position = provider.position;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.my_location, color: Colors.white),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Mi ubicación actual',
                  key: Key('current_location_title'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(provider.message, style: const TextStyle(color: Colors.white70)),
          if (provider.loading) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(
              color: Colors.white,
              backgroundColor: Colors.white24,
            ),
          ],
          if (position != null) ...[
            const SizedBox(height: 16),
            Text(
              'Latitud: '
              '${position.latitude.toStringAsFixed(6)}',
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              'Longitud: '
              '${position.longitude.toStringAsFixed(6)}',
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              'Precisión: ± '
              '${position.accuracy.toStringAsFixed(1)} m',
              key: const Key('location_accuracy'),
              style: const TextStyle(color: Color(0xFFB5E7D4)),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('refresh_location'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white70),
              ),
              onPressed: provider.loading ? null : provider.refreshLocation,
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar ubicación'),
            ),
          ),
          if (position != null)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.primary,
                ),
                onPressed: () async {
                  final opened = await provider.openMap(
                    position.latitude,
                    position.longitude,
                  );

                  if (!context.mounted) return;

                  if (!opened) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No se pudo abrir el mapa.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.map_outlined),
                label: const Text('Ver mi ubicación'),
              ),
            ),
          if (provider.status == LocationStatus.disabled ||
              provider.status == LocationStatus.deniedForever)
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () async {
                final opened = await provider.openSettings();

                if (!context.mounted) return;

                if (!opened) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No se pudieron abrir los ajustes.'),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.settings),
              label: const Text('Abrir configuración'),
            ),
        ],
      ),
    );
  }
}
