import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/incidencia.dart';

class StorageService {
  static const _key = 'incidencias';

  Future<void> guardar(Incidencia incidencia) async {
    final prefs = await SharedPreferences.getInstance();
    final lista = await obtenerTodas();
    lista.add(incidencia);
    final jsonList = lista.map((e) => e.toJson()).toList();
    await prefs.setString(_key, jsonEncode(jsonList));
  }

  Future<List<Incidencia>> obtenerTodas() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final List<dynamic> jsonList = jsonDecode(raw);
    return jsonList.map((e) => Incidencia.fromJson(e)).toList();
  }
}