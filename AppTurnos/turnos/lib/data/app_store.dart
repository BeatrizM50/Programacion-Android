import 'package:flutter/material.dart';

import '../models/cliente.dart';
import '../models/enums.dart';
import '../models/estilista.dart';
import '../models/servicio.dart';
import '../models/turno.dart';
import '../utils/formato.dart';
import 'datos_prueba.dart';

/// Motivo por el que una franja horaria no puede elegirse.
enum MotivoFranja {
  libre,
  salonCerrado,
  yaPaso,
  ocupadoEstilista,
  ocupadoCliente,
  cierraTarde,
}

/// Una franja de 30 minutos de la cuadrícula del formulario.
class FranjaTurno {
  const FranjaTurno({
    required this.inicio,
    required this.disponible,
    required this.motivo,
  });

  final DateTime inicio;
  final bool disponible;
  final MotivoFranja motivo;
}

/// Fuente de verdad en memoria de la aplicación.
///
/// Contiene el catálogo, los clientes y los turnos, además de las reglas de
/// negocio (solapes, horarios libres, duración y precio). Notifica a las vistas
/// cada vez que cambian los datos.
class AppStore extends ChangeNotifier {
  AppStore() {
    _cargarDatos();
  }

  /// Hora de apertura del salón (9:00).
  static const int horaApertura = 9;

  /// Hora de cierre del salón (19:00).
  static const int horaCierre = 19;

  /// Duración de cada franja en minutos.
  static const int minutosFranja = 30;

  final List<Servicio> _servicios = [];
  final List<Estilista> _estilistas = [];
  final List<Cliente> _clientes = [];
  final List<Turno> _turnos = [];

  ThemeMode _themeMode = ThemeMode.system;
  int _secuencia = 0;

  void _cargarDatos() {
    final datos = construirDatosPrueba();
    _servicios.addAll(datos.servicios);
    _estilistas.addAll(datos.estilistas);
    _clientes.addAll(datos.clientes);
    _turnos.addAll(datos.turnos);
    _secuencia = datos.siguienteSecuencia;
  }

  // ---------------------------------------------------------------- catálogo

  List<Servicio> get servicios => List.unmodifiable(_servicios);
  List<Estilista> get estilistas => List.unmodifiable(_estilistas);

  Servicio? servicioPorId(String id) {
    for (final s in _servicios) {
      if (s.id == id) return s;
    }
    return null;
  }

  Estilista? estilistaPorId(String id) {
    for (final e in _estilistas) {
      if (e.id == id) return e;
    }
    return null;
  }

  List<Servicio> serviciosDe(Iterable<String> ids) => [
    for (final id in ids) ?servicioPorId(id),
  ];

  // ----------------------------------------------------------------- clientes

  List<Cliente> get clientes => List.unmodifiable(_clientes);

  Cliente? clientePorId(String id) {
    for (final c in _clientes) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Turno> turnosDeCliente(String clienteId) =>
      _turnos.where((t) => t.clienteId == clienteId).toList()
        ..sort((a, b) => b.inicio.compareTo(a.inicio));

  /// Cantidad de turnos programados de un cliente.
  int turnosProgramadosDeCliente(String clienteId) => _turnos
      .where((t) => t.clienteId == clienteId && t.estado.esProgramado)
      .length;

  bool telefonoEnUso(String telefono, {String? exceptoId}) => _clientes.any(
    (c) => c.telefono == telefono && c.id != exceptoId,
  );

  Cliente agregarCliente({
    required String nombre,
    required String telefono,
    required Genero genero,
    String? correo,
  }) {
    final cliente = Cliente(
      id: _nuevoId('cli'),
      nombre: nombre.trim(),
      telefono: telefono.trim(),
      genero: genero,
      correo: (correo == null || correo.trim().isEmpty) ? null : correo.trim(),
    );
    _clientes.add(cliente);
    notifyListeners();
    return cliente;
  }

  void actualizarCliente(
    String id, {
    required String nombre,
    required String telefono,
    required Genero genero,
    String? correo,
  }) {
    final idx = _clientes.indexWhere((c) => c.id == id);
    if (idx == -1) return;
    _clientes[idx] = _clientes[idx].copyWith(
      nombre: nombre.trim(),
      telefono: telefono.trim(),
      genero: genero,
      correo: (correo == null || correo.trim().isEmpty) ? null : correo.trim(),
    );
    notifyListeners();
  }

  /// Elimina un cliente y su historial. Devuelve false si tiene turnos
  /// programados (no se puede eliminar).
  bool eliminarCliente(String id) {
    if (turnosProgramadosDeCliente(id) > 0) return false;
    _clientes.removeWhere((c) => c.id == id);
    _turnos.removeWhere((t) => t.clienteId == id);
    notifyListeners();
    return true;
  }

  // ------------------------------------------------------------------ turnos

  List<Turno> get turnos => List.unmodifiable(_turnos);

  Turno? turnoPorId(String id) {
    for (final t in _turnos) {
      if (t.id == id) return t;
    }
    return null;
  }

  // -------------------------------------------------------- cálculos de turno

  int duracionTotal(Turno turno) => serviciosDe(
    turno.serviciosIds,
  ).fold(0, (total, s) => total + s.duracionMinutos);

  int duracionDeServicios(Iterable<String> ids) => serviciosDe(
    ids,
  ).fold(0, (total, s) => total + s.duracionMinutos);

  DateTime finTurno(Turno turno) =>
      turno.inicio.add(Duration(minutes: duracionTotal(turno)));

  double precioTotal(Turno turno) =>
      serviciosDe(turno.serviciosIds).fold(0, (total, s) => total + s.precio);

  double precioDeServicios(Iterable<String> ids) =>
      serviciosDe(ids).fold(0, (total, s) => total + s.precio);

  /// Turnos de un día concreto, ordenados por hora de inicio.
  List<Turno> turnosDelDia(DateTime dia) {
    final objetivo = Formato.soloFecha(dia);
    final lista = _turnos
        .where((t) => Formato.mismoDia(t.inicio, objetivo))
        .toList();
    lista.sort((a, b) => a.inicio.compareTo(b.inicio));
    return lista;
  }

  int programadosDelDia(DateTime dia) =>
      turnosDelDia(dia).where((t) => t.estado.esProgramado).length;

  int completadosDelDia(DateTime dia) =>
      turnosDelDia(dia).where((t) => t.estado.esCompletado).length;

  /// Ingreso estimado: programados + completados, sin cancelados.
  double ingresoDelDia(DateTime dia) => turnosDelDia(dia)
      .where((t) => !t.estado.esCancelado)
      .fold(0, (total, t) => total + precioTotal(t));

  /// Cantidad de turnos programados de un estilista en un día.
  int programadosDeEstilistaEn(DateTime dia, String estilistaId) =>
      turnosDelDia(dia)
          .where((t) => t.estilistaId == estilistaId && t.estado.esProgramado)
          .length;

  // ----------------------------------------------------------- reglas de solape

  /// True si hay solape entre dos intervalos [inicio, fin).
  static bool _seSolapan(DateTime aInicio, DateTime aFin, DateTime bInicio, DateTime bFin) =>
      aInicio.isBefore(bFin) && bInicio.isBefore(aFin);

  /// True si algún turno programado del estilista se solapa con el intervalo.
  bool estilistaOcupado(
    String estilistaId,
    DateTime inicio,
    DateTime fin, {
    String? turnoExcluido,
  }) => _turnos.any(
    (t) =>
        t.id != turnoExcluido &&
        t.estilistaId == estilistaId &&
        t.estado.esProgramado &&
        _seSolapan(t.inicio, finTurno(t), inicio, fin),
  );

  bool clienteOcupado(
    String clienteId,
    DateTime inicio,
    DateTime fin, {
    String? turnoExcluido,
  }) => _turnos.any(
    (t) =>
        t.id != turnoExcluido &&
        t.clienteId == clienteId &&
        t.estado.esProgramado &&
        _seSolapan(t.inicio, finTurno(t), inicio, fin),
  );

  /// Valida un turno (nuevo o editado). Devuelve null si es válido o el
  /// mensaje de error correspondiente.
  String? validarTurno({
    required String? clienteId,
    required String? estilistaId,
    required List<String> serviciosIds,
    required DateTime? inicio,
    String? turnoExcluido,
    DateTime? ahora,
  }) {
    final momento = ahora ?? DateTime.now();
    if (clienteId == null) return 'Selecciona un cliente';
    if (serviciosIds.isEmpty) return 'Elige al menos un servicio';
    if (estilistaId == null) return 'Selecciona un estilista';
    if (inicio == null) return 'Elige una hora para el turno';
    if (inicio.weekday == DateTime.sunday) return 'El salón cierra los domingos';
    if (inicio.isBefore(momento)) {
      return 'No puedes agendar un turno en el pasado';
    }
    final duracion = duracionDeServicios(serviciosIds);
    final fin = inicio.add(Duration(minutes: duracion));
    final cierre = DateTime(inicio.year, inicio.month, inicio.day, horaCierre);
    if (fin.isAfter(cierre)) {
      return 'El turno debe terminar a las 19:00 como máximo';
    }
    final estilista = estilistaPorId(estilistaId);
    if (estilista == null) return 'Selecciona un estilista';
    if (!estilista.realizaTodos(serviciosIds)) {
      return 'El estilista no realiza todos los servicios';
    }
    if (estilistaOcupado(
      estilistaId,
      inicio,
      fin,
      turnoExcluido: turnoExcluido,
    )) {
      return 'El estilista ya tiene un turno en ese horario';
    }
    if (clienteOcupado(
      clienteId,
      inicio,
      fin,
      turnoExcluido: turnoExcluido,
    )) {
      return 'El cliente ya tiene un turno en ese horario';
    }
    return null;
  }

  /// Franjas de 30 minutos del formulario para una fecha, con su disponibilidad.
  List<FranjaTurno> franjasDelDia({
    required DateTime fecha,
    required String? estilistaId,
    required String? clienteId,
    required int duracionMinutos,
    String? turnoExcluido,
    DateTime? ahora,
  }) {
    final momento = ahora ?? DateTime.now();
    final cierre = DateTime(fecha.year, fecha.month, fecha.day, horaCierre);
    final domingo = fecha.weekday == DateTime.sunday;
    final resultado = <FranjaTurno>[];

    var actual = DateTime(fecha.year, fecha.month, fecha.day, horaApertura);
    while (actual.hour < horaCierre ||
        (actual.hour == horaCierre && actual.minute == 0)) {
      if (actual.hour == horaCierre) break;
      final fin = actual.add(Duration(minutes: duracionMinutos));

      MotivoFranja motivo;
      if (domingo) {
        motivo = MotivoFranja.salonCerrado;
      } else if (!actual.isAfter(momento)) {
        motivo = MotivoFranja.yaPaso;
      } else if (duracionMinutos <= 0) {
        motivo = MotivoFranja.libre;
      } else if (fin.isAfter(cierre)) {
        motivo = MotivoFranja.cierraTarde;
      } else if (estilistaId != null &&
          estilistaOcupado(
            estilistaId,
            actual,
            fin,
            turnoExcluido: turnoExcluido,
          )) {
        motivo = MotivoFranja.ocupadoEstilista;
      } else if (clienteId != null &&
          clienteOcupado(
            clienteId,
            actual,
            fin,
            turnoExcluido: turnoExcluido,
          )) {
        motivo = MotivoFranja.ocupadoCliente;
      } else {
        motivo = MotivoFranja.libre;
      }

      resultado.add(
        FranjaTurno(
          inicio: actual,
          disponible: motivo == MotivoFranja.libre,
          motivo: motivo,
        ),
      );
      actual = actual.add(const Duration(minutes: minutosFranja));
    }
    return resultado;
  }

  /// Estilistas que realizan *todos* los servicios indicados.
  List<Estilista> estilistasParaServicios(Iterable<String> serviciosIds) {
    if (serviciosIds.isEmpty) return const [];
    return _estilistas.where((e) => e.realizaTodos(serviciosIds)).toList();
  }

  // ------------------------------------------------------------- mutaciones

  Turno crearTurno({
    required String clienteId,
    required String estilistaId,
    required List<String> serviciosIds,
    required DateTime inicio,
    String? notas,
  }) {
    final ahora = DateTime.now();
    final turno = Turno(
      id: _nuevoId('tur'),
      clienteId: clienteId,
      estilistaId: estilistaId,
      serviciosIds: serviciosIds,
      inicio: inicio,
      notas: (notas == null || notas.trim().isEmpty) ? null : notas.trim(),
      creadoEn: ahora,
      modificadoEn: ahora,
    );
    _turnos.add(turno);
    notifyListeners();
    return turno;
  }

  void actualizarTurno(
    String id, {
    required String clienteId,
    required String estilistaId,
    required List<String> serviciosIds,
    required DateTime inicio,
    String? notas,
  }) {
    final idx = _turnos.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final tieneNotas = notas != null && notas.trim().isNotEmpty;
    _turnos[idx] = _turnos[idx].copyWith(
      clienteId: clienteId,
      estilistaId: estilistaId,
      serviciosIds: List.of(serviciosIds),
      inicio: inicio,
      notas: tieneNotas ? notas.trim() : null,
      limpiarNotas: !tieneNotas,
    );
    notifyListeners();
  }

  void cambiarEstado(String id, EstadoTurno estado) {
    final idx = _turnos.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    if (!_turnos[idx].estado.esProgramado && estado != EstadoTurno.cancelado) {
      return;
    }
    _turnos[idx] = _turnos[idx].copyWith(
      estado: estado,
      modificadoEn: DateTime.now(),
    );
    notifyListeners();
  }

  void completarTurno(String id) => cambiarEstado(id, EstadoTurno.completado);

  void cancelarTurno(String id) => cambiarEstado(id, EstadoTurno.cancelado);

  // ------------------------------------------------------------------- tema

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  // ------------------------------------------------------------------- ids

  String _nuevoId(String prefijo) {
    _secuencia++;
    return '$prefijo-${_secuencia.toString().padLeft(3, '0')}';
  }
}
