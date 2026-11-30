import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/activity.dart';
import 'activity_edit_screen.dart';
import '../services/activity_service.dart';

class ActivityDetailScreen extends StatelessWidget {
  final Activity activity;

  const ActivityDetailScreen({super.key, required this.activity});

  Future<void> _deleteActivity(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar actividad'),
        content: Text(
          '¿Estás seguro de que deseas eliminar "${activity.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ActivityService().deleteActivity(activity.id);

    if (!context.mounted) return;

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto =
        activity.imagePath != null && File(activity.imagePath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de actividad'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Editar actividad',
            onPressed: () async {
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (context) => ActivityEditScreen(activity: activity),
                ),
              );

              if (result == true && context.mounted) {
                Navigator.pop(context, true);
              }
            },
          ),

          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Eliminar actividad',
            onPressed: () => _deleteActivity(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              activity.title,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            if (hasPhoto) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(activity.imagePath!),
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 24),
            ],

            const Text(
              'Descripción',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(activity.description, style: const TextStyle(fontSize: 16)),

            const SizedBox(height: 24),

            const Text(
              'Categoría',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Chip(
              avatar: const Icon(Icons.category),
              label: Text(activity.category),
            ),

            const SizedBox(height: 24),

            const Text(
              'Fecha y hora del registro',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              '${activity.dateTime.day.toString().padLeft(2, '0')}/'
              '${activity.dateTime.month.toString().padLeft(2, '0')}/'
              '${activity.dateTime.year}',
              style: const TextStyle(fontSize: 16),
            ),

            Text(
              '${activity.dateTime.hour.toString().padLeft(2, '0')}:'
              '${activity.dateTime.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 16),
            ),

            if (activity.latitude != null && activity.longitude != null) ...[
              const SizedBox(height: 24),

              const Text(
                'Ubicación',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              Text('Latitud: ${activity.latitude}'),
              Text('Longitud: ${activity.longitude}'),
            ],
          ],
        ),
      ),
    );
  }
}
