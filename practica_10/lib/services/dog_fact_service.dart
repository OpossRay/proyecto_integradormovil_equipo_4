import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/dog_fact.dart';

class DogFactService {
  static const String _baseUrl = 'https://dogapi.dog/api/v2/facts';

  Future<List<DogFact>> getRandomFacts({int limit = 1}) async {
    final url = Uri.parse('$_baseUrl?limit=$limit');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = jsonDecode(response.body);

      final List<dynamic> factsData = jsonData['data'];

      return factsData.map((fact) => DogFact.fromJson(fact)).toList();
    } else {
      throw Exception(
        'No se pudieron obtener las curiosidades. '
        'Código: ${response.statusCode}',
      );
    }
  }
}
