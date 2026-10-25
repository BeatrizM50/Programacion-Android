/// Datos iniciales que otras pantallas envían al formulario de turno mediante
/// `extra` en la ruta.
class DatosInicialesTurno {
  const DatosInicialesTurno({this.clienteId, this.servicioId, this.fecha});

  final String? clienteId;
  final String? servicioId;
  final DateTime? fecha;
}
