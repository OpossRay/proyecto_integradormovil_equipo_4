import 'package:flutter/material.dart';
import '../models/incidencia.dart';
import 'package:intl/intl.dart';

class DetailScreen extends StatelessWidget {
  final Incidencia incidencia;
  const DetailScreen({super.key, required this.incidencia});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(incidencia.titulo)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Categoría: ${incidencia.categoria}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(incidencia.descripcion),
          const SizedBox(height: 16),
          Text('Fecha: ${DateFormat('dd/MM/yyyy HH:mm').format(incidencia.fechaHora)}'),
          if (incidencia.latitud != null)
            Text('Ubicación: ${incidencia.latitud!.toStringAsFixed(5)}, ${incidencia.longitud!.toStringAsFixed(5)}'),
        ],
      ),
    );
  }
}