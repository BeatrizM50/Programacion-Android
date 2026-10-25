import 'enums.dart';

/// Cliente del salón.
class Cliente {
  Cliente({
    required this.id,
    required this.nombre,
    required this.telefono,
    required this.genero,
    this.correo,
    DateTime? fechaRegistro,
  }) : fechaRegistro = fechaRegistro ?? DateTime.now();

  final String id;
  final String nombre;

  /// Exactamente 8 dígitos.
  final String telefono;
  final Genero genero;
  final String? correo;
  final DateTime fechaRegistro;

  /// Inicial usada por el avatar circular del diseño.
  String get inicial => nombre.isEmpty ? '?' : nombre.trim()[0].toUpperCase();

  Cliente copyWith({
    String? nombre,
    String? telefono,
    Genero? genero,
    String? correo,
  }) => Cliente(
    id: id,
    nombre: nombre ?? this.nombre,
    telefono: telefono ?? this.telefono,
    genero: genero ?? this.genero,
    correo: correo ?? this.correo,
    fechaRegistro: fechaRegistro,
  );

  @override
  bool operator ==(Object other) => other is Cliente && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
