import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/inspection.dart';

class StorageService {
  static const String _key = 'inspection360_records';

  final SharedPreferences _preferences;

  StorageService(this._preferences);

  List<Inspection> loadInspections() {
    final data = _preferences.getString(_key);

    if (data == null || data.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(data) as List<dynamic>;

    return decoded.map((item) {
      return Inspection.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  Future<void> saveInspections(List<Inspection> inspections) async {
    final encoded = jsonEncode(
      inspections.map((item) => item.toJson()).toList(),
    );

    final saved = await _preferences.setString(_key, encoded);

    if (!saved) {
      throw StateError('No se pudo guardar la evidencia.');
    }
  }

  Future<String> savePhoto(String originalPath, String id) async {
    final documents = await getApplicationDocumentsDirectory();

    final folder = Directory(p.join(documents.path, 'inspections'));

    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final extension = p.extension(originalPath);

    final destination = p.join(
      folder.path,
      '$id${extension.isEmpty ? '.jpg' : extension}',
    );

    final photo = await File(originalPath).copy(destination);

    return photo.path;
  }

  Future<void> deletePhoto(String path) async {
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }
}
