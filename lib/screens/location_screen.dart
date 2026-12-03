import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/punto_interes.dart';
import '../providers/location_provider.dart';
import '../services/location_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_point_dialog.dart';
import '../widgets/location_card.dart';
import '../widgets/point_card.dart';

class LocationScreen extends StatelessWidget {
  const LocationScreen({super.key});

  void _message(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showPointDialog(
    BuildContext context, {
    PuntoInteres? point,
  }) async {
    final provider = context.read<LocationProvider>();

    final result = await showDialog<PointInput>(
      context: context,
      builder: (_) => AddPointDialog(
        point: point,
        currentLatitude: provider.position?.latitude,
        currentLongitude: provider.position?.longitude,
      ),
    );

    if (result == null || !context.mounted) return;

    final bool saved;

    if (point == null) {
      saved = await provider.addPoint(
        result.name,
        result.latitude,
        result.longitude,
      );
    } else {
      saved = await provider.updatePoint(
        point.id,
        result.name,
        result.latitude,
        result.longitude,
      );
    }

    if (!context.mounted) return;

    _message(
      context,
      saved
          ? 'Lugar guardado correctamente.'
          : provider.storageError ?? 'No se pudo guardar el lugar.',
    );
  }

  Future<void> _deletePoint(BuildContext context, PuntoInteres point) async {
    final provider = context.read<LocationProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar lugar'),
        content: Text('¿Deseas eliminar "${point.nombre}"?'),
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

    if (confirmed != true || !context.mounted) return;

    final deleted = await provider.removePoint(point.id);

    if (!context.mounted) return;

    _message(
      context,
      deleted ? 'Lugar eliminado.' : 'No se pudo eliminar el lugar.',
    );
  }

  Future<void> _openMap(BuildContext context, PuntoInteres point) async {
    final opened = await context.read<LocationProvider>().openMap(
      point.latitud,
      point.longitud,
    );

    if (!context.mounted) return;

    if (!opened) {
      _message(context, 'No se pudo abrir el mapa.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LocationProvider>();
    final points = provider.points;

    return Scaffold(
      appBar: AppBar(
        title: const Text('GeoPuntos'),
        actions: [
          IconButton(
            tooltip: 'Información',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showAboutDialog(
                context: context,
                applicationName: 'GeoPuntos',
                applicationVersion: '1.0.0',
                children: const [
                  Text(
                    'Gestión de puntos de interés, '
                    'geolocalización y mapas externos.',
                  ),
                ],
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_point'),
        onPressed: provider.saving ? null : () => _showPointDialog(context),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Guardar lugar'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomScrollView(
              slivers: [
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
                  sliver: SliverToBoxAdapter(child: LocationCard()),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Lugares guardados',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                        Text(
                          '${points.length} lugares',
                          style: const TextStyle(color: AppTheme.textSoft),
                        ),
                      ],
                    ),
                  ),
                ),
                if (provider.storageError != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        provider.storageError!,
                        style: const TextStyle(color: AppTheme.danger),
                      ),
                    ),
                  ),
                if (points.isEmpty)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(
                            Icons.location_searching,
                            size: 56,
                            color: AppTheme.primary,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No hay lugares guardados',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Registra tus ubicaciones '
                            'favoritas para consultar '
                            'sus distancias.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textSoft),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    sliver: SliverList.separated(
                      itemCount: points.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final point = points[index];

                        final distance = provider.distanceTo(point);

                        return PointCard(
                          key: ValueKey(point.id),
                          point: point,
                          distance: LocationService.formatDistance(distance),
                          onMap: () => _openMap(context, point),
                          onEdit: () => _showPointDialog(context, point: point),
                          onDelete: () => _deletePoint(context, point),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
