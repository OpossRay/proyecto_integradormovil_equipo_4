import 'package:flutter/material.dart';
import '../models/incidencia.dart';
import '../services/storage_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});
  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _categoria = 'Mantenimiento';
  double? _lat, _lng;
  bool _obteniendoUbicacion = false;

  final _storage = StorageService();
  final _locationService = LocationService();
  final _notifService = NotificationService();

  Future<void> _obtenerUbicacion() async {
    setState(() => _obteniendoUbicacion = true);
    final pos = await _locationService.obtenerUbicacion();
    setState(() {
      _lat = pos?.latitude;
      _lng = pos?.longitude;
      _obteniendoUbicacion = false;
    });
    if (pos == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo obtener la ubicación. Verifica permisos y GPS.')),
      );
    }
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final incidencia = Incidencia(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: _tituloCtrl.text.trim(),
      descripcion: _descCtrl.text.trim(),
      categoria: _categoria,
      latitud: _lat,
      longitud: _lng,
      fechaHora: DateTime.now(),
    );

    await _storage.guardar(incidencia);
    await _notifService.mostrarNotificacion(
      'Reporte guardado',
      '${incidencia.titulo} se registró correctamente.',
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Reporte')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _tituloCtrl,
              decoration: const InputDecoration(labelText: 'Título'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'El título es obligatorio' : null,
            ),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(labelText: 'Descripción'),
              maxLines: 3,
              validator: (v) => (v == null || v.length < 10) ? 'Mínimo 10 caracteres' : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _categoria,
              items: ['Mantenimiento', 'Seguridad', 'Limpieza', 'Otro']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _categoria = v!),
              decoration: const InputDecoration(labelText: 'Categoría'),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on),
                title: Text(_lat != null ? 'Lat: ${_lat!.toStringAsFixed(5)}, Lng: ${_lng!.toStringAsFixed(5)}' : 'Sin ubicación'),
                trailing: _obteniendoUbicacion
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : TextButton(onPressed: _obtenerUbicacion, child: const Text('Obtener GPS')),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save),
              label: const Text('Guardar Reporte'),
            ),
          ],
        ),
      ),
    );
  }
}