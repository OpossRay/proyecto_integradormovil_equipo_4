import 'package:flutter/material.dart';
import 'services/notification_service.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().inicializar();
  runApp(const MaterialApp(
    title: 'Reporte de Incidencias',
    home: HomeScreen(),
    debugShowCheckedModeBanner: false,
  ));
}