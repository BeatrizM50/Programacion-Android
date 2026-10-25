import 'enums.dart';

/// Turno de un cliente con un estilista, que incluye uno o varios servicios.
///
/// La duración total, la hora de fin y el precio total no se almacenan: se
/// calculan a partir de los servicios del catálogo.
class Turno {
  Turno({
    required this.id,
    required this.clienteId,
    required this.estilistaId,
    required List<String> serviciosIds,
    required this.inicio,
    this.notas,
    this.estado = EstadoTurno.programado,
    DateTime? creadoEn,
    DateTime? modificadoEn,
  }) : serviciosIds = List.unmodifiable(serviciosIds),
       creadoEn = creadoEn ?? DateTime.now(),
       modificadoEn = modificadoEn ?? creadoEn ?? DateTime.now();

  final String id;
  final String clienteId;
  final String estilistaId;
  final List<String> serviciosIds;

  /// Fecha y hora de inicio del turno.
  final DateTime inicio;
  final String? notas;
  final EstadoTurno estado;
  final DateTime creadoEn;
  final DateTime modificadoEn;

  Turno copyWith({
    String? clienteId,
    String? estilistaId,
    List<String>? serviciosIds,
    DateTime? inicio,
    String? notas,
    EstadoTurno? estado,
    DateTime? modificadoEn,
    bool limpiarNotas = false,
  }) => Turno(
    id: id,
    clienteId: clienteId ?? this.clienteId,
    estilistaId: estilistaId ?? this.estilistaId,
    serviciosIds: serviciosIds ?? this.serviciosIds,
    inicio: inicio ?? this.inicio,
    notas: limpiarNotas ? null : (notas ?? this.notas),
    estado: estado ?? this.estado,
    creadoEn: creadoEn,
    modificadoEn: modificadoEn ?? DateTime.now(),
  );

  @override
  bool operator ==(Object other) => other is Turno && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
