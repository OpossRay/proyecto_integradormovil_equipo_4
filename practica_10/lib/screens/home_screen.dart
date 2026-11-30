import 'package:material_ui/material_ui.dart';

import '../models/activity.dart';
import '../services/activity_service.dart';
import 'activity_form_screen.dart';
import 'activity_detail_screen.dart';
import 'api_posts_screen.dart';
import 'dog_facts_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ActivityService _activityService = ActivityService();

  List<Activity> _activities = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    final activities = await _activityService.getActivities();

    if (!mounted) return;

    setState(() {
      _activities = activities;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de Actividades'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '¡Bienvenido!',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tienes ${_activities.length} actividades registradas.',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ApiPostsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.article),
                      label: const Text('Consultar publicaciones de la API'),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DogFactsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.pets),
                      label: const Text('Descubrir curiosidades de perros'),
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Mis actividades',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _activities.isEmpty
                        ? const Center(
                            child: Text(
                              'Todavía no tienes actividades.\n'
                              '¡Registra tu primera actividad!',
                              textAlign: TextAlign.center,
                            ),
                          )
                        : ListView.builder(
                            itemCount: _activities.length,
                            itemBuilder: (context, index) {
                              final activity = _activities[index];

                              return Card(
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.event_note,
                                    size: 32,
                                  ),
                                  title: Text(activity.title),
                                  subtitle: Text(activity.category),
                                  trailing: const Icon(
                                    Icons.arrow_forward_ios,
                                    size: 16,
                                  ),
                                  onTap: () async {
                                    final result = await Navigator.push<bool>(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ActivityDetailScreen(
                                              activity: activity,
                                            ),
                                      ),
                                    );

                                    if (result == true) {
                                      await _loadActivities();
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (context) => const ActivityFormScreen()),
          );

          if (result == true) {
            await _loadActivities();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
