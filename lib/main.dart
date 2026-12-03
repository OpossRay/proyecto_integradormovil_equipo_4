import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/inspection_provider.dart';
import 'screens/inspection_screen.dart';
import 'services/camera_service.dart';
import 'services/sensor_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();

  runApp(MyApp(preferences: preferences));
}

class MyApp extends StatelessWidget {
  final SharedPreferences preferences;
  final CameraService? cameraService;
  final SensorService? sensorService;
  final bool enableHardware;

  const MyApp({
    super.key,
    required this.preferences,
    this.cameraService,
    this.sensorService,
    this.enableHardware = true,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InspectionProvider(
        cameraService ?? CameraService(),
        sensorService ?? SensorService(),
        StorageService(preferences),
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Inspección360',
        theme: AppTheme.light(),
        home: _HardwareLifecycle(enabled: enableHardware),
      ),
    );
  }
}

class _HardwareLifecycle extends StatefulWidget {
  final bool enabled;

  const _HardwareLifecycle({required this.enabled});

  @override
  State<_HardwareLifecycle> createState() => _HardwareLifecycleState();
}

class _HardwareLifecycleState extends State<_HardwareLifecycle>
    with WidgetsBindingObserver {
  late InspectionProvider _provider;

  bool _background = false;

  @override
  void initState() {
    super.initState();

    _provider = context.read<InspectionProvider>();

    if (widget.enabled) {
      WidgetsBinding.instance.addObserver(this);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        _provider.startSensors();

        unawaited(_provider.recoverLostPhoto());
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_background) {
        _background = false;
        _provider.startSensors();
      }
    } else if (state == AppLifecycleState.paused) {
      // Mantiene las lecturas recientes mientras
      // existe una captura de cámara en curso.
      if (!_provider.busy) {
        _background = true;

        unawaited(_provider.stopSensors());
      }
    }
  }

  @override
  void dispose() {
    if (widget.enabled) {
      WidgetsBinding.instance.removeObserver(this);
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const InspectionScreen();
  }
}
