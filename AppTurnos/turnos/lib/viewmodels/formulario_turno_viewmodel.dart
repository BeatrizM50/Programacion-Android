import '../data/app_store.dart';
import '../models/cliente.dart';
import '../models/datos_iniciales.dart';
import '../models/enums.dart';
import '../models/estilista.dart';
import '../models/servicio.dart';
import '../models/turno.dart';
import '../utils/formato.dart';
import 'view_model_base.dart';

/// ViewModel del formulario de turno (alta y edición).
///
/// Concentra la selección del formulario, la validación y el cálculo de las
/// franjas horarias disponibles. Las reglas de negocio viven en [AppStore].
class FormularioTurnoViewModel extends ViewModelBase {
  factory FormularioTurnoViewModel(
    AppStore store, {
    String? turnoId,
    Turno? turnoInicial,
    DatosInicialesTurno? iniciales,
  }) {
    return FormularioTurnoViewModel._(
      store,
      turnoInicial?.id ?? turnoId,
      turnoInicial: turnoInicial,
      iniciales: iniciales,
    );
  }

  FormularioTurnoViewModel._(
    super.store,
    this._turnoId, {
    Turno? turnoInicial,
    DatosInicialesTurno? iniciales,
  }) {
    if (turnoInicial != null) {
      _clienteId = turnoInicial.clienteId;
      _serviciosSeleccionados = turnoInicial.serviciosIds.toSet();
      _estilistaId = turnoInicial.estilistaId;
      _fecha = Formato.soloFecha(turnoInicial.inicio);
      _hora = turnoInicial.inicio;
      _notas = turnoInicial.notas ?? '';
      _ajustarPublicoAlCliente();
    } else if (iniciales != null) {
      _clienteId = iniciales.clienteId;
      if (iniciales.servicioId != null) {
        _serviciosSeleccionados = {iniciales.servicioId!};
      }
      _fecha = iniciales.fecha == null
          ? Formato.soloFecha(DateTime.now())
          : Formato.soloFecha(iniciales.fecha!);
      _ajustarPublicoAlCliente();
    } else {
      _fecha = Formato.soloFecha(DateTime.now());
    }
    _snapshotInicial = _snapshot();
  }

  final String? _turnoId;
  String? _clienteId;
  Set<String> _serviciosSeleccionados = {};
  Publico? _filtroPublico;
  String? _estilistaId;
  DateTime? _fecha;
  DateTime? _hora;
  String _notas = '';
  bool _intentoGuardar = false;
  String? _aviso;
  late String _snapshotInicial;

  String _snapshot() {
    final servicios = _serviciosSeleccionados.toList()..sort();
    return [
      _clienteId ?? '',
      servicios.join(','),
      _estilistaId ?? '',
      _fecha?.toIso8601String() ?? '',
      _hora?.toIso8601String() ?? '',
      _notas.trim(),
    ].join('|');
  }

  /// True si el usuario modificó algo respecto al estado inicial.
  bool get hayCambios => _snapshot() != _snapshotInicial;

  // ------------------------------------------------------------------ estado

  bool get esEdicion => _turnoId != null;
  String? get turnoId => _turnoId;
  String? get clienteId => _clienteId;
  Publico? get filtroPublico => _filtroPublico;
  String? get estilistaId => _estilistaId;
  DateTime? get fecha => _fecha;
  DateTime? get hora => _hora;
  String get notas => _notas;
  bool get intentoGuardar => _intentoGuardar;

  /// Aviso temporal mostrado cuando se limpia el estilista seleccionado.
  String? get aviso => _aviso;

  void descartarAviso() {
    if (_aviso == null) return;
    _aviso = null;
    notifyListeners();
  }

  Cliente? get cliente => _clienteId == null ? null : store.clientePorId(_clienteId!);

  /// Servicios elegidos, ordenados según el catálogo.
  List<Servicio> get serviciosElegidos => store.servicios
      .where((s) => _serviciosSeleccionados.contains(s.id))
      .toList();

  bool estaSeleccionado(String servicioId) =>
      _serviciosSeleccionados.contains(servicioId);

  /// Catálogo filtrado por el público elegido, agrupado por categoría.
  Map<CategoriaServicio, List<Servicio>> get serviciosPorCategoria {
    final mapa = <CategoriaServicio, List<Servicio>>{};
    for (final categoria in CategoriaServicio.values) {
      final lista = store.servicios.where((s) {
        if (s.categoria != categoria) return false;
        if (_filtroPublico == null) return true;
        return s.publico == _filtroPublico || s.publico == Publico.unisex;
      }).toList();
      if (lista.isNotEmpty) mapa[categoria] = lista;
    }
    return mapa;
  }

  List<Estilista> get estilistasDisponibles =>
      store.estilistasParaServicios(_serviciosSeleccionados);

  int get duracion => store.duracionDeServicios(_serviciosSeleccionados);

  double get precio => store.precioDeServicios(_serviciosSeleccionados);

  DateTime? get fin => _hora?.add(Duration(minutes: duracion));

  List<FranjaTurno> get franjas {
    if (_fecha == null) return const [];
    return store.franjasDelDia(
      fecha: _fecha!,
      estilistaId: _estilistaId,
      clienteId: _clienteId,
      duracionMinutos: duracion,
      turnoExcluido: _turnoId,
    );
  }

  bool get hayFranjasLibres => franjas.any((f) => f.disponible);

  bool get cambioAlgo =>
      _clienteId != null ||
      _serviciosSeleccionados.isNotEmpty ||
      _estilistaId != null ||
      _hora != null ||
      _notas.trim().isNotEmpty;

  // ------------------------------------------------------------------ errores

  String? get errorCliente =>
      _clienteId == null ? 'Selecciona un cliente' : null;

  String? get errorServicios =>
      _serviciosSeleccionados.isEmpty ? 'Elige al menos un servicio' : null;

  String? get errorEstilista =>
      _estilistaId == null ? 'Selecciona un estilista' : null;

  String? get errorFecha {
    if (_fecha == null) return 'Elige una fecha válida (no domingos)';
    if (_fecha!.weekday == DateTime.sunday) {
      return 'Elige una fecha válida (no domingos)';
    }
    final hoy = Formato.soloFecha(DateTime.now());
    if (_fecha!.isBefore(hoy)) return 'Elige una fecha válida (no domingos)';
    return null;
  }

  String? get errorHora {
    if (_hora == null) return 'Elige una hora para el turno';
    return store.validarTurno(
      clienteId: _clienteId,
      estilistaId: _estilistaId,
      serviciosIds: _serviciosSeleccionados.toList(),
      inicio: _hora,
      turnoExcluido: _turnoId,
    );
  }

  /// Valida el formulario completo y devuelve el primer error encontrado.
  String? validar() {
    _intentoGuardar = true;
    notifyListeners();
    return errorCliente ??
        errorServicios ??
        errorEstilista ??
        errorFecha ??
        errorHora;
  }

  // ----------------------------------------------------------------- acciones

  void setCliente(String? id) {
    _clienteId = id;
    _ajustarPublicoAlCliente();
    _revisarEstilista();
    _revisarHora();
    notifyListeners();
  }

  void toggleServicio(String servicioId) {
    if (_serviciosSeleccionados.contains(servicioId)) {
      _serviciosSeleccionados.remove(servicioId);
    } else {
      _serviciosSeleccionados.add(servicioId);
    }
    _revisarEstilista();
    _revisarHora();
    notifyListeners();
  }

  void setFiltroPublico(Publico? publico) {
    _filtroPublico = publico;
    notifyListeners();
  }

  void setEstilista(String? id) {
    _estilistaId = id;
    _revisarHora();
    notifyListeners();
  }

  void setFecha(DateTime? fecha) {
    _fecha = fecha == null ? null : Formato.soloFecha(fecha);
    _revisarHora();
    notifyListeners();
  }

  void setHora(DateTime? hora) {
    _hora = hora;
    notifyListeners();
  }

  void setNotas(String valor) {
    _notas = valor;
    notifyListeners();
  }

  void _ajustarPublicoAlCliente() {
    final c = cliente;
    if (c == null) return;
    _filtroPublico = c.genero == Genero.mujer ? Publico.mujeres : Publico.hombres;
  }

  /// Si el estilista elegido ya no realiza los servicios, se limpia y se avisa.
  void _revisarEstilista() {
    if (_estilistaId == null) return;
    if (!store.estilistasParaServicios(
      _serviciosSeleccionados,
    ).any((e) => e.id == _estilistaId)) {
      _estilistaId = null;
      _aviso = 'El estilista elegido no realiza todos los servicios';
    }
  }

  /// Limpia la hora elegida si dejó de estar disponible.
  void _revisarHora() {
    if (_hora == null || _fecha == null) return;
    final disponible = franjas.any(
      (f) => f.disponible && f.inicio == _hora,
    );
    if (!disponible) _hora = null;
  }

  /// Guarda el turno. Devuelve el turno guardado o null si no es válido.
  Turno? guardar() {
    if (validar() != null) return null;
    if (_turnoId == null) {
      final turno = store.crearTurno(
        clienteId: _clienteId!,
        estilistaId: _estilistaId!,
        serviciosIds: serviciosElegidos.map((s) => s.id).toList(),
        inicio: _hora!,
        notas: _notas,
      );
      return turno;
    }
    store.actualizarTurno(
      _turnoId,
      clienteId: _clienteId!,
      estilistaId: _estilistaId!,
      serviciosIds: serviciosElegidos.map((s) => s.id).toList(),
      inicio: _hora!,
      notas: _notas,
    );
    return store.turnoPorId(_turnoId);
  }
}
