/// Estilista del salón. La lista es de solo lectura y se carga con los datos
/// de prueba.
class Estilista {
  const Estilista({
    required this.id,
    required this.nombre,
    required this.avatar,
    required this.serviciosIds,
  });

  final String id;
  final String nombre;

  /// Ruta del avatar. El diseño usa iniciales, por lo que puede ir vacía.
  final String avatar;

  /// Identificadores de los servicios que realiza.
  final List<String> serviciosIds;

  /// Inicial usada por el avatar circular del diseño.
  String get inicial => nombre.isEmpty ? '?' : nombre.trim()[0].toUpperCase();

  /// True si el estilista realiza todos los servicios indicados.
  bool realizaTodos(Iterable<String> servicios) =>
      servicios.every(serviciosIds.contains);

  @override
  bool operator ==(Object other) => other is Estilista && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
