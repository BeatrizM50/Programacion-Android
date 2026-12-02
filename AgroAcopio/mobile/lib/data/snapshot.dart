import 'models.dart';

/// Fotografía completa de los datos de un productor.
///
/// Es lo que se descarga del servidor y lo que se guarda en SQLite para
/// poder consultar la app sin conexión.
class SnapshotDatos {
  const SnapshotDatos({
    required this.productor,
    required this.lotes,
    required this.pagos,
    required this.productos,
    required this.configuracion,
    required this.eventos,
    required this.ultimaSincronizacion,
  });

  final Productor productor;
  final List<Lote> lotes;
  final List<Pago> pagos;
  final List<Producto> productos;
  final Configuracion? configuracion;
  final Map<String, List<Evento>> eventos;
  final DateTime? ultimaSincronizacion;
}
