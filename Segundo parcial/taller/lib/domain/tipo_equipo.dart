/// Tipos de dispositivo que recibe el taller.
enum TipoEquipo {
  celular('Celular'),
  tablet('Tablet'),
  laptop('Laptop'),
  otro('Otro');

  const TipoEquipo(this.etiqueta);

  final String etiqueta;

  static TipoEquipo desdeNombre(String nombre) {
    return TipoEquipo.values.firstWhere(
      (tipo) => tipo.name == nombre,
      orElse: () => TipoEquipo.otro,
    );
  }
}
