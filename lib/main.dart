import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/location_provider.dart';
import 'screens/location_screen.dart';
import 'services/location_service.dart';
import 'services/storage_service.dart';
import 'services/map_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();

  runApp(MyApp(preferences: preferences));
}

class MyApp extends StatelessWidget {
  final SharedPreferences preferences;

  final LocationService? locationService;
  final MapService? mapService;

  const MyApp({
    super.key,
    required this.preferences,
    this.locationService,
    this.mapService,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LocationProvider(
        locationService ?? LocationService(),
        StorageService(preferences),
        mapService ?? MapService(),
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'GeoPuntos',
        theme: AppTheme.light(),
        home: const LocationScreen(),
      ),
    );
  }
}
