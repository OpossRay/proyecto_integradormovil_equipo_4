import 'package:flutter/material.dart';

import '../models/punto_interes.dart';

class PointInput {
  final String name;
  final double latitude;
  final double longitude;

  const PointInput({
    required this.name,
    required this.latitude,
    required this.longitude,
  });
}

class AddPointDialog extends StatefulWidget {
  final PuntoInteres? point;
  final double? currentLatitude;
  final double? currentLongitude;

  const AddPointDialog({
    super.key,
    this.point,
    this.currentLatitude,
    this.currentLongitude,
  });

  @override
  State<AddPointDialog> createState() => _AddPointDialogState();
}

class _AddPointDialogState extends State<AddPointDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;

  @override
  void initState() {
    super.initState();

    _name = TextEditingController(text: widget.point?.nombre ?? '');

    _latitude = TextEditingController(
      text:
          widget.point?.latitud.toString() ??
          widget.currentLatitude?.toStringAsFixed(6) ??
          '',
    );

    _longitude = TextEditingController(
      text:
          widget.point?.longitud.toString() ??
          widget.currentLongitude?.toStringAsFixed(6) ??
          '',
    );
  }

  double? _parse(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  String? _validateCoordinate(String? value, double min, double max) {
    final number = _parse(value ?? '');

    if (number == null || !number.isFinite) {
      return 'Ingresa una coordenada válida';
    }

    if (number < min || number > max) {
      return 'Debe estar entre $min y $max';
    }

    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      PointInput(
        name: _name.text.trim(),
        latitude: _parse(_latitude.text)!,
        longitude: _parse(_longitude.text)!,
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _latitude.dispose();
    _longitude.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.point != null;

    return AlertDialog(
      title: Text(editing ? 'Editar lugar' : 'Guardar lugar'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('point_name'),
                controller: _name,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Nombre del lugar',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingresa un nombre';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('point_latitude'),
                controller: _latitude,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(labelText: 'Latitud'),
                validator: (value) => _validateCoordinate(value, -90, 90),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('point_longitude'),
                controller: _longitude,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(labelText: 'Longitud'),
                validator: (value) => _validateCoordinate(value, -180, 180),
              ),
              if (widget.currentLatitude != null &&
                  widget.currentLongitude != null) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () {
                    _latitude.text = widget.currentLatitude!.toStringAsFixed(6);

                    _longitude.text = widget.currentLongitude!.toStringAsFixed(
                      6,
                    );
                  },
                  icon: const Icon(Icons.my_location),
                  label: const Text('Usar mi ubicación actual'),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('save_point'),
          onPressed: _save,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
