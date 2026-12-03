import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/inspection.dart';
import '../theme/app_theme.dart';

class InspectionCard extends StatelessWidget {
  final Inspection inspection;
  final VoidCallback onTap;

  const InspectionCard({
    super.key,
    required this.inspection,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('dd/MM/yyyy HH:mm').format(inspection.createdAt);

    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(inspection.imagePath),
            width: 62,
            height: 62,
            fit: BoxFit.cover,
            cacheWidth: 160,
            errorBuilder: (_, _, _) {
              return const SizedBox(
                width: 62,
                height: 62,
                child: Icon(
                  Icons.broken_image_outlined,
                  color: AppTheme.textSoft,
                ),
              );
            },
          ),
        ),
        title: Text(
          inspection.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '$date\n${inspection.source}',
          style: const TextStyle(color: AppTheme.textSoft),
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
