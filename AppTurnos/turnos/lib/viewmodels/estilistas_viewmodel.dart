import '../models/estilista.dart';
import '../models/servicio.dart';
import '../utils/formato.dart';
import 'view_model_base.dart';

/// ViewModel de la pantalla Estilistas.
class EstilistasViewModel extends ViewModelBase {
  EstilistasViewModel(super.store);

  List<Estilista> get estilistas => store.estilistas;

  int get totalProfesionales => store.estilistas.length;

  int get totalProgramadosHoy =>
      store.turnosDelDia(DateTime.now()).where((t) => t.estado.esProgramado).length;

  int turnosHoy(Estilista estilista) =>
      store.programadosDeEstilistaEn(DateTime.now(), estilista.id);

  /// Servicios del estilista agrupados por categoría para mostrarlos con Wrap.
  Map<String, List<Servicio>> serviciosPorCategoria(Estilista estilista) {
    final mapa = <String, List<Servicio>>{};
    for (final servicio in store.serviciosDe(estilista.serviciosIds)) {
      mapa.putIfAbsent(servicio.categoria.etiqueta, () => []).add(servicio);
    }
    return mapa;
  }

  /// Texto "3 turnos hoy" / "Sin turnos hoy".
  String resumenTurnos(Estilista estilista) {
    final cantidad = turnosHoy(estilista);
    if (cantidad == 0) return 'Sin turnos hoy';
    return cantidad == 1 ? '1 turno hoy' : '$cantidad turnos hoy';
  }

  String get resumenEncabezado {
    final profesionales = totalProfesionales == 1
        ? '1 profesional'
        : '$totalProfesionales profesionales';
    final turnos = totalProgramadosHoy == 1
        ? '1 turno programado hoy'
        : '$totalProgramadosHoy turnos programados hoy';
    return '$profesionales · $turnos';
  }
}
