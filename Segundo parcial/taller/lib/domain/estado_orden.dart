/// Estados por los que pasa una orden de reparación.
///
/// El flujo definido por el taller es:
/// recibida -> enReparacion -> lista -> entregada
/// y cualquier orden que todavía no fue entregada puede cancelarse.
enum EstadoOrden {
  recibida('Recibida'),
  enReparacion('En reparación'),
  lista('Lista'),
  entregada('Entregada'),
  cancelada('Cancelada');

  const EstadoOrden(this.etiqueta);

  /// Texto que se muestra en la interfaz.
  final String etiqueta;

  static EstadoOrden desdeNombre(String nombre) {
    return EstadoOrden.values.firstWhere(
      (estado) => estado.name == nombre,
      orElse: () => EstadoOrden.recibida,
    );
  }

  /// Una orden está abierta mientras no se haya entregado ni cancelado.
  bool get estaAbierta =>
      this == EstadoOrden.recibida ||
      this == EstadoOrden.enReparacion ||
      this == EstadoOrden.lista;

  /// Transiciones permitidas desde este estado.
  ///
  /// Para pasar de `recibida` a `enReparacion` se usa la acción "Tomar orden"
  /// (que además asigna un técnico responsable), no un cambio de estado suelto.
  List<EstadoOrden> get transicionesPermitidas => switch (this) {
    EstadoOrden.recibida => const [EstadoOrden.enReparacion, EstadoOrden.cancelada],
    EstadoOrden.enReparacion => const [EstadoOrden.lista, EstadoOrden.cancelada],
    EstadoOrden.lista => const [
      EstadoOrden.entregada,
      EstadoOrden.enReparacion,
      EstadoOrden.cancelada,
    ],
    EstadoOrden.entregada => const [],
    EstadoOrden.cancelada => const [],
  };
}
