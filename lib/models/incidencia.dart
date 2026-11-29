class Incidencia {
  final String id;
  final String titulo;
  final String descripcion;
  final String categoria;
  final double? latitud;
  final double? longitud;
  final DateTime fechaHora;

  Incidencia({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.categoria,
    this.latitud,
    this.longitud,
    required this.fechaHora,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'descripcion': descripcion,
        'categoria': categoria,
        'latitud': latitud,
        'longitud': longitud,
        'fechaHora': fechaHora.toIso8601String(),
      };

  factory Incidencia.fromJson(Map<String, dynamic> json) => Incidencia(
        id: json['id'],
        titulo: json['titulo'],
        descripcion: json['descripcion'],
        categoria: json['categoria'],
        latitud: json['latitud']?.toDouble(),
        longitud: json['longitud']?.toDouble(),
        fechaHora: DateTime.parse(json['fechaHora']),
      );
}