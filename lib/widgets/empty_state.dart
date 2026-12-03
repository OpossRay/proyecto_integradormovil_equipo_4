import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 72,
              color: AppTheme.primary,
            ),
            SizedBox(height: 16),
            Text(
              'No hay tareas para mostrar',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Agrega una actividad o selecciona otro filtro.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
