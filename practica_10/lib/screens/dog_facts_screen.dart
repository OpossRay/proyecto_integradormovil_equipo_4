import 'package:material_ui/material_ui.dart';

import '../models/dog_fact.dart';
import '../services/dog_fact_service.dart';

class DogFactsScreen extends StatefulWidget {
  const DogFactsScreen({super.key});

  @override
  State<DogFactsScreen> createState() => _DogFactsScreenState();
}

class _DogFactsScreenState extends State<DogFactsScreen> {
  final DogFactService _dogFactService = DogFactService();

  DogFact? _dogFact;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadFact();
  }

  Future<void> _loadFact() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final facts = await _dogFactService.getRandomFacts();

      if (!mounted) return;

      setState(() {
        _dogFact = facts.isNotEmpty ? facts.first : null;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'No se pudo obtener la curiosidad.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Curiosidades de perros')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _isLoading
              ? const CircularProgressIndicator()
              : _errorMessage != null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 50),
                    const SizedBox(height: 16),
                    Text(_errorMessage!),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadFact,
                      child: const Text('Reintentar'),
                    ),
                  ],
                )
              : _dogFact == null
              ? const Text('No hay curiosidades disponibles.')
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.pets, size: 80, color: Colors.brown),
                    const SizedBox(height: 24),
                    const Text(
                      '¿Sabías que...?',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          _dogFact!.body,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _loadFact,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Descubrir otra curiosidad'),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
