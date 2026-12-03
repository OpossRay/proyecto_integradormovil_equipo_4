import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/inspection.dart';
import '../providers/inspection_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/sensor_card.dart';

class InspectionDetailScreen extends StatelessWidget {
  final Inspection inspection;

  const InspectionDetailScreen({super.key, required this.inspection});

  Future<void> _delete(BuildContext context) async {
    final provider = context.read<InspectionProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar evidencia'),
        content: const Text(
          'Se eliminarán el registro y su '
          'fotografía de la aplicación.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final deleted = await provider.deleteInspection(inspection.id);

    if (!context.mounted) return;

    if (deleted) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo eliminar la evidencia.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<InspectionProvider, bool>(
      (provider) => provider.busy,
    );

    final date = DateFormat('dd/MM/yyyy HH:mm:ss').format(inspection.createdAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detalle de evidencia',
          style: TextStyle(fontSize: 20),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(
              File(inspection.imagePath),
              height: 260,
              width: double.infinity,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) {
                return const SizedBox(
                  height: 200,
                  child: Center(child: Icon(Icons.broken_image, size: 64)),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          Text(
            inspection.title,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Registrada: $date',
            style: const TextStyle(color: AppTheme.textSoft),
          ),
          Text('Origen: ${inspection.source}'),
          const SizedBox(height: 14),
          Text(
            inspection.description.isEmpty
                ? 'Sin observaciones'
                : inspection.description,
          ),
          const SizedBox(height: 20),
          const Text(
            'Lecturas almacenadas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          SensorCard(
            title: 'Acelerómetro',
            unit: 'm/s²',
            reading: inspection.accelerometer,
          ),
          const SizedBox(height: 12),
          SensorCard(
            title: 'Giroscopio',
            unit: 'rad/s',
            reading: inspection.gyroscope,
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: AppTheme.danger),
            onPressed: busy ? null : () => _delete(context),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Eliminar evidencia'),
          ),
        ],
      ),
    );
  }
}
