import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/punto_interes.dart';

class StorageService {
  static const String _key = 'geopuntos_locations';

  final SharedPreferences _preferences;

  StorageService(this._preferences);

  List<PuntoInteres> loadPoints() {
    final stored = _preferences.getString(_key);

    if (stored == null || stored.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(stored) as List<dynamic>;

    return decoded.map((item) {
      return PuntoInteres.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  Future<void> savePoints(List<PuntoInteres> points) async {
    final encoded = jsonEncode(points.map((point) => point.toJson()).toList());

    final saved = await _preferences.setString(_key, encoded);

    if (!saved) {
      throw StateError('No se pudieron guardar las ubicaciones.');
    }
  }
}
