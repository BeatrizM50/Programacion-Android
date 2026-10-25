import 'enums.dart';

/// Servicio ofrecido por el salón. El catálogo es de solo lectura.
class Servicio {
  const Servicio({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.duracionMinutos,
    required this.precio,
    required this.publico,
  });

  final String id;
  final String nombre;
  final CategoriaServicio categoria;
  final int duracionMinutos;
  final double precio;
  final Publico publico;

  @override
  bool operator ==(Object other) => other is Servicio && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
