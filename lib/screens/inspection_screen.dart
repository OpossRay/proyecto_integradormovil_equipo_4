import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/inspection.dart';
import '../models/sensor_reading.dart';
import '../providers/inspection_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/inspection_card.dart';
import '../widgets/sensor_card.dart';
import 'inspection_detail_screen.dart';

class InspectionScreen extends StatelessWidget {
  const InspectionScreen({super.key});

  Future<void> _newInspection(BuildContext context) async {
    final provider = context.read<InspectionProvider>();

    final input = await showDialog<_InspectionInput>(
      context: context,
      builder: (_) => const _InspectionDialog(),
    );

    if (input == null || !context.mounted) {
      return;
    }

    await provider.createInspection(
      title: input.title,
      description: input.description,
      fromCamera: input.fromCamera,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(provider.message ?? 'Operación finalizada.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<InspectionProvider, bool>(
      (provider) => provider.busy,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspección360'),
        actions: [
          IconButton(
            tooltip: 'Información',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showAboutDialog(
                context: context,
                applicationName: 'Inspección360',
                applicationVersion: '1.0.0',
                children: const [
                  Text(
                    'Bitácora de inspecciones '
                    'con cámara y sensores.',
                  ),
                ],
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('new_inspection'),
        onPressed: busy ? null : () => _newInspection(context),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Nueva evidencia'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: _SummaryCard(),
                  ),
                ),
                if (busy)
                  const SliverToBoxAdapter(child: LinearProgressIndicator()),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Sensores en tiempo real',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Selector<InspectionProvider, SensorReading?>(
                      selector: (_, provider) => provider.accelerometer,
                      builder: (_, reading, _) => SensorCard(
                        title: 'Acelerómetro',
                        unit: 'm/s²',
                        reading: reading,
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Selector<InspectionProvider, SensorReading?>(
                      selector: (_, provider) => provider.gyroscope,
                      builder: (_, reading, _) => SensorCard(
                        title: 'Giroscopio',
                        unit: 'rad/s',
                        reading: reading,
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Historial de evidencias',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Selector<InspectionProvider, List<Inspection>>(
                  selector: (_, provider) => provider.inspections,
                  builder: (context, items, _) {
                    if (items.isEmpty) {
                      return const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Icon(
                                Icons.photo_library_outlined,
                                size: 54,
                                color: AppTheme.primary,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'No hay evidencias registradas',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      sliver: SliverList.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final inspection = items[index];

                          return InspectionCard(
                            key: ValueKey(inspection.id),
                            inspection: inspection,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => InspectionDetailScreen(
                                    inspection: inspection,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 90)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    final count = context.select<InspectionProvider, int>(
      (provider) => provider.inspections.length,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Resumen de inspecciones',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Evidencias registradas',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _InspectionInput {
  final String title;
  final String description;
  final bool fromCamera;

  const _InspectionInput({
    required this.title,
    required this.description,
    required this.fromCamera,
  });
}

class _InspectionDialog extends StatefulWidget {
  const _InspectionDialog();

  @override
  State<_InspectionDialog> createState() => _InspectionDialogState();
}

class _InspectionDialogState extends State<_InspectionDialog> {
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();

  final _description = TextEditingController();

  void _submit(bool fromCamera) {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.pop(
      context,
      _InspectionInput(
        title: _title.text.trim(),
        description: _description.text.trim(),
        fromCamera: fromCamera,
      ),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Registrar evidencia'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('inspection_title'),
                controller: _title,
                maxLength: 80,
                decoration: const InputDecoration(
                  labelText: 'Nombre de inspección',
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
                controller: _description,
                maxLines: 3,
                maxLength: 250,
                decoration: const InputDecoration(labelText: 'Observaciones'),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('take_photo'),
                  onPressed: () => _submit(true),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Tomar fotografía'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _submit(false),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Elegir de galería'),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
}
