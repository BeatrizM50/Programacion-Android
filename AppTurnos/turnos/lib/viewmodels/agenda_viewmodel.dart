import '../models/enums.dart';
import '../models/estilista.dart';
import '../models/turno.dart';
import '../utils/formato.dart';
import 'view_model_base.dart';

/// ViewModel de la pantalla Agenda.
class AgendaViewModel extends ViewModelBase {
  AgendaViewModel(super.store)
    : _fechaSeleccionada = Formato.soloFecha(DateTime.now());

  DateTime _fechaSeleccionada;
  String? _estilistaId;
  EstadoTurno? _estado;

  DateTime get fechaSeleccionada => _fechaSeleccionada;

  /// Filtro por estilista; null representa "Todos".
  String? get estilistaId => _estilistaId;

  /// Filtro por estado; null representa "Todos".
  EstadoTurno? get estado => _estado;

  bool get esDomingo => _fechaSeleccionada.weekday == DateTime.sunday;

  List<Estilista> get estilistas => store.estilistas;

  /// Los siete días de la semana que contiene la fecha seleccionada.
  List<DateTime> get semana {
    final lunes = _fechaSeleccionada.subtract(
      Duration(days: _fechaSeleccionada.weekday - DateTime.monday),
    );
    return List.generate(
      7,
      (i) => DateTime(lunes.year, lunes.month, lunes.day + i),
    );
  }

  String get tituloMes => Formato.mesAnio(_fechaSeleccionada);

  /// Turnos del día que cumplen los filtros activos.
  List<Turno> get turnos {
    var lista = store.turnosDelDia(_fechaSeleccionada);
    if (_estilistaId != null) {
      lista = lista.where((t) => t.estilistaId == _estilistaId).toList();
    }
    if (_estado != null) {
      lista = lista.where((t) => t.estado == _estado).toList();
    }
    return lista;
  }

  /// True si el día tiene turnos pero los filtros los descartan.
  bool get filtrosSinResultados {
    final delDia = store.turnosDelDia(_fechaSeleccionada);
    return delDia.isNotEmpty && turnos.isEmpty;
  }

  int get programados =>
      store.turnosDelDia(_fechaSeleccionada).where((t) => t.estado.esProgramado).length;

  int get completados => store
      .turnosDelDia(_fechaSeleccionada)
      .where((t) => t.estado.esCompletado)
      .length;

  double get ingreso => store.ingresoDelDia(_fechaSeleccionada);

  void seleccionarFecha(DateTime fecha) {
    _fechaSeleccionada = Formato.soloFecha(fecha);
    notifyListeners();
  }

  void irASemana(int delta) {
    _fechaSeleccionada = _fechaSeleccionada.add(Duration(days: 7 * delta));
    notifyListeners();
  }

  void filtrarPorEstilista(String? id) {
    _estilistaId = _estilistaId == id ? null : id;
    notifyListeners();
  }

  void establecerEstilista(String? id) {
    _estilistaId = id;
    notifyListeners();
  }

  void filtrarPorEstado(EstadoTurno? nuevo) {
    _estado = nuevo;
    notifyListeners();
  }

  void limpiarFiltros() {
    _estilistaId = null;
    _estado = null;
    notifyListeners();
  }
}
