class PuntoInteres {
  final String id;
  final String nombre;
  final double latitud;
  final double longitud;

  const PuntoInteres({
    required this.id,
    required this.nombre,
    required this.latitud,
    required this.longitud,
  });

  PuntoInteres copyWith({String? nombre, double? latitud, double? longitud}) {
    return PuntoInteres(
      id: id,
      nombre: nombre ?? this.nombre,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'latitud': latitud,
      'longitud': longitud,
    };
  }

  factory PuntoInteres.fromJson(Map<String, dynamic> json) {
    return PuntoInteres(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      latitud: (json['latitud'] as num).toDouble(),
      longitud: (json['longitud'] as num).toDouble(),
    );
  }

  static bool coordenadasValidas(double latitud, double longitud) {
    return latitud.isFinite &&
        longitud.isFinite &&
        latitud >= -90 &&
        latitud <= 90 &&
        longitud >= -180 &&
        longitud <= 180;
  }
}
