import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../models/incidencia.dart';
import 'form_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  final _api = ApiService();
  List<Incidencia> _locales = [];
  List<Map<String, dynamic>> _remotas = [];
  bool _cargandoApi = false;
  String? _errorApi;

  @override
  void initState() {
    super.initState();
    _cargarLocales();
    _cargarApi();
  }

  Future<void> _cargarLocales() async {
    final lista = await _storage.obtenerTodas();
    setState(() => _locales = lista);
  }

  Future<void> _cargarApi() async {
    setState(() { _cargandoApi = true; _errorApi = null; });
    try {
      final datos = await _api.obtenerIncidenciasRemotas();
      setState(() => _remotas = datos);
    } catch (e) {
      setState(() => _errorApi = 'No se pudieron cargar los datos remotos');
    } finally {
      setState(() => _cargandoApi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Incidencias')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const FormScreen()));
          _cargarLocales();
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () async { await _cargarLocales(); await _cargarApi(); },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Mis Reportes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_locales.isEmpty) const Text('Sin reportes guardados'),
            ..._locales.map((i) => Card(
              child: ListTile(
                title: Text(i.titulo),
                subtitle: Text('${i.categoria} · ${i.fechaHora.toString().substring(0, 16)}'),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(incidencia: i))),
              ),
            )),
            const Divider(height: 32),
            const Text('API Remota (JSONPlaceholder)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_cargandoApi) const Center(child: CircularProgressIndicator()),
            if (_errorApi != null) Text(_errorApi!, style: const TextStyle(color: Colors.red)),
            ..._remotas.map((r) => Card(
              child: ListTile(title: Text(r['title']), subtitle: Text('ID: ${r['id']}')),
            )),
          ],
        ),
      ),
    );
  }
}