import '../data/models.dart';
import '../data/snapshot.dart';

enum EstadoConexion { comprobando, enLinea, sinConexion }

const Object _sinCambio = Object();

/// Estado completo de la sesión del productor.
class SessionState {
  const SessionState({
    this.productor,
    this.lotes = const [],
    this.pagos = const [],
    this.productos = const [],
    this.configuracion,
    this.eventos = const {},
    this.ultimaSincronizacion,
    this.conexion = EstadoConexion.comprobando,
    this.mensaje,
    this.sincronizando = false,
    this.cargando = true,
  });

  factory SessionState.fromSnapshot(
    SnapshotDatos snapshot, {
    EstadoConexion conexion = EstadoConexion.comprobando,
    String? mensaje,
    bool sincronizando = false,
  }) {
    return SessionState(
      productor: snapshot.productor,
      lotes: snapshot.lotes,
      pagos: snapshot.pagos,
      productos: snapshot.productos,
      configuracion: snapshot.configuracion,
      eventos: snapshot.eventos,
      ultimaSincronizacion: snapshot.ultimaSincronizacion,
      conexion: conexion,
      mensaje: mensaje,
      sincronizando: sincronizando,
      cargando: false,
    );
  }

  final Productor? productor;
  final List<Lote> lotes;
  final List<Pago> pagos;
  final List<Producto> productos;
  final Configuracion? configuracion;
  final Map<String, List<Evento>> eventos;
  final DateTime? ultimaSincronizacion;
  final EstadoConexion conexion;
  final String? mensaje;
  final bool sincronizando;
  final bool cargando;

  bool get autenticado => productor != null;
  bool get enLinea => conexion == EstadoConexion.enLinea;
  bool get sinConexion => conexion == EstadoConexion.sinConexion;

  double get totalAcreditado => productor?.totalAcreditado ?? 0;
  double get totalPagado => productor?.totalPagado ?? 0;
  double get saldo => productor?.saldo ?? 0;

  Lote? lotePorId(String id) {
    for (final lote in lotes) {
      if (lote.id == id) return lote;
    }
    return null;
  }

  List<Evento> eventosDelLote(String loteId) {
    final lista = List<Evento>.of(eventos[loteId] ?? const []);
    lista.sort((a, b) => a.fecha.compareTo(b.fecha));
    return lista;
  }

  List<Lote> get lotesRecientes {
    final lista = List<Lote>.of(lotes);
    lista.sort((a, b) => b.created.compareTo(a.created));
    return lista;
  }

  SessionState copyWith({
    Object? productor = _sinCambio,
    List<Lote>? lotes,
    List<Pago>? pagos,
    List<Producto>? productos,
    Object? configuracion = _sinCambio,
    Map<String, List<Evento>>? eventos,
    Object? ultimaSincronizacion = _sinCambio,
    EstadoConexion? conexion,
    Object? mensaje = _sinCambio,
    bool? sincronizando,
    bool? cargando,
  }) {
    return SessionState(
      productor: identical(productor, _sinCambio)
          ? this.productor
          : productor as Productor?,
      lotes: lotes ?? this.lotes,
      pagos: pagos ?? this.pagos,
      productos: productos ?? this.productos,
      configuracion: identical(configuracion, _sinCambio)
          ? this.configuracion
          : configuracion as Configuracion?,
      eventos: eventos ?? this.eventos,
      ultimaSincronizacion: identical(ultimaSincronizacion, _sinCambio)
          ? this.ultimaSincronizacion
          : ultimaSincronizacion as DateTime?,
      conexion: conexion ?? this.conexion,
      mensaje: identical(mensaje, _sinCambio)
          ? this.mensaje
          : mensaje as String?,
      sincronizando: sincronizando ?? this.sincronizando,
      cargando: cargando ?? this.cargando,
    );
  }
}
