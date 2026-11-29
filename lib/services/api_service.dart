import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  Future<List<Map<String, dynamic>>> obtenerIncidenciasRemotas() async {
    final response = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/posts'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.take(5).cast<Map<String, dynamic>>().toList();
    }
    throw Exception('Error al cargar datos remotos');
  }
}