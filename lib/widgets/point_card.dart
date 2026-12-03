import 'package:flutter/material.dart';

import '../models/punto_interes.dart';
import '../theme/app_theme.dart';

class PointCard extends StatelessWidget {
  final PuntoInteres point;
  final String distance;
  final VoidCallback onMap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const PointCard({
    super.key,
    required this.point,
    required this.distance,
    required this.onMap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE1EEEB),
                  foregroundColor: AppTheme.primary,
                  child: Icon(Icons.location_on_outlined),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    point.nombre,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Opciones del lugar',
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    }

                    if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Editar')),
                    PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Latitud: '
              '${point.latitud.toStringAsFixed(6)}',
              style: const TextStyle(color: AppTheme.textSoft),
            ),
            Text(
              'Longitud: '
              '${point.longitud.toStringAsFixed(6)}',
              style: const TextStyle(color: AppTheme.textSoft),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  avatar: const Icon(Icons.straighten, size: 18),
                  label: Text(distance),
                ),
                TextButton.icon(
                  onPressed: onMap,
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Abrir mapa'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
