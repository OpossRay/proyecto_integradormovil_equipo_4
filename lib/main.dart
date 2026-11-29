import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() => runApp(const BitacoraApp());

class BitacoraApp extends StatelessWidget {
  const BitacoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bitácora de Inspección',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const BitacoraPage(),
    );
  }
}

class BitacoraPage extends StatefulWidget {
  const BitacoraPage({super.key});

  @override
  State<BitacoraPage> createState() => _BitacoraPageState();
}

class _BitacoraPageState extends State<BitacoraPage> {
  final ImagePicker _picker = ImagePicker();

  File? _foto;
  DateTime? _fechaHora;

  // Últimos valores de sensores
  double ax = 0, ay = 0, az = 0;
  double gx = 0, gy = 0, gz = 0;

  StreamSubscription<AccelerometerEvent>? _accSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  @override
  void initState() {
    super.initState();
    // Se leen los sensores sin bloquear la UI (streams asíncronos)
    _accSub = accelerometerEventStream().listen((e) {
      if (!mounted) return;
      setState(() {
        ax = e.x;
        ay = e.y;
        az = e.z;
      });
    });

    _gyroSub = gyroscopeEventStream().listen((e) {
      if (!mounted) return;
      setState(() {
        gx = e.x;
        gy = e.y;
        gz = e.z;
      });
    });
  }

  @override
  void dispose() {
    _accSub?.cancel();
    _gyroSub?.cancel();
    super.dispose();
  }

  Future<void> _capturarFoto(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      // Manejo de cancelación de cámara/galería
      if (file == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Captura cancelada por el usuario')),
        );
        return;
      }

      setState(() {
        _foto = File(file.path);
        _fechaHora = DateTime.now();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al capturar: $e')),
      );
    }
  }

  String _fmt(double v) => v.toStringAsFixed(3);

  @override
  Widget build(BuildContext context) {
    final fechaStr = _fechaHora == null
        ? 'Sin fecha'
        : DateFormat('dd/MM/yyyy HH:mm:ss').format(_fechaHora!);

    return Scaffold(
      appBar: AppBar(title: const Text('Bitácora de Inspección')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---- Acciones de cámara ----
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Cámara'),
                    onPressed: () => _capturarFoto(ImageSource.camera),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galería'),
                    onPressed: () => _capturarFoto(ImageSource.gallery),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ---- Tarjeta de evidencia ----
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tarjeta de Evidencia',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Divider(height: 24),

                    // Fotografía
                    if (_foto != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          _foto!,
                          height: 220,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Container(
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text('Sin fotografía capturada'),
                        ),
                      ),
                    const SizedBox(height: 12),

                    // Fecha y hora
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 18),
                        const SizedBox(width: 6),
                        Text('Fecha/Hora: $fechaStr'),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Acelerómetro
                    Text(
                      'Acelerómetro (m/s²)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    _filaSensor('X', _fmt(ax), 'Y', _fmt(ay), 'Z', _fmt(az)),
                    const SizedBox(height: 16),

                    // Giroscopio
                    Text(
                      'Giroscopio (rad/s)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    _filaSensor('X', _fmt(gx), 'Y', _fmt(gy), 'Z', _fmt(gz)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Inclina o mueve el dispositivo para ver variar los valores.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _filaSensor(
    String e1,
    String v1,
    String e2,
    String v2,
    String e3,
    String v3,
  ) {
    return Row(
      children: [
        Expanded(child: _chip(e1, v1)),
        const SizedBox(width: 8),
        Expanded(child: _chip(e2, v2)),
        const SizedBox(width: 8),
        Expanded(child: _chip(e3, v3)),
      ],
    );
  }

  Widget _chip(String eje, String valor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.teal.shade200),
      ),
      child: Column(
        children: [
          Text(eje, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(valor, style: const TextStyle(fontFamily: 'monospace')),
        ],
      ),
    );
  }
}