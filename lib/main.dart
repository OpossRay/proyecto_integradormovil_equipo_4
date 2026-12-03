import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'providers/task_provider.dart';
import 'services/task_service.dart';
import 'screens/task_list_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();

  await initializeDateFormatting('es_MX', null);

  runApp(
    MyApp(preferences: preferences),
  );
}

class MyApp extends StatelessWidget {
  final SharedPreferences preferences;

  const MyApp({
    super.key,
    required this.preferences,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskProvider(
        TaskService(preferences),
      ),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Planifica',
        theme: AppTheme.light(),
        home: const TaskListScreen(),
      ),
    );
  }
}
