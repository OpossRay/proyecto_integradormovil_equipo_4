import 'package:material_ui/material_ui.dart';

import '../models/api_post.dart';

class ApiPostDetailScreen extends StatelessWidget {
  final ApiPost post;

  const ApiPostDetailScreen({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Publicación #${post.id}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Publicación ${post.id}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 16),
            Text(post.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            const Text(
              'Contenido',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(post.body, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            Text('Usuario: ${post.userId}'),
          ],
        ),
      ),
    );
  }
}
