import 'package:flutter/material.dart';

import '../models/sensor_reading.dart';
import '../theme/app_theme.dart';

class SensorCard extends StatelessWidget {
  final String title;
  final String unit;
  final SensorReading? reading;

  const SensorCard({
    super.key,
    required this.title,
    required this.unit,
    required this.reading,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
                Text(unit, style: const TextStyle(color: AppTheme.textSoft)),
              ],
            ),
            const SizedBox(height: 14),
            if (reading == null)
              const Text(
                'Lectura no disponible',
                style: TextStyle(color: AppTheme.textSoft),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: _AxisValue(axis: 'X', value: reading!.x),
                  ),
                  Expanded(
                    child: _AxisValue(axis: 'Y', value: reading!.y),
                  ),
                  Expanded(
                    child: _AxisValue(axis: 'Z', value: reading!.z),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _AxisValue extends StatelessWidget {
  final String axis;
  final double value;

  const _AxisValue({required this.axis, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(axis, style: const TextStyle(color: AppTheme.textSoft)),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value.toStringAsFixed(2),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
        ),
      ],
    );
  }
}
