import '../models/cliente.dart';
import '../models/estilista.dart';
import '../models/servicio.dart';
import '../models/turno.dart';
import '../utils/formato.dart';
import 'view_model_base.dart';

/// ViewModel de la pantalla Detalle de turno.
class DetalleTurnoViewModel extends ViewModelBase {
  DetalleTurnoViewModel(super.store, this.turnoId);

  final String turnoId;

  Turno? get turno => store.turnoPorId(turnoId);

  /// True cuando la ruta trae un identificador que no existe.
  bool get noExiste => turno == null;

  Cliente? get cliente {
    final t = turno;
    return t == null ? null : store.clientePorId(t.clienteId);
  }

  Estilista? get estilista {
    final t = turno;
    return t == null ? null : store.estilistaPorId(t.estilistaId);
  }

  List<Servicio> get servicios {
    final t = turno;
    return t == null ? const [] : store.serviciosDe(t.serviciosIds);
  }

  int get duracion {
    final t = turno;
    return t == null ? 0 : store.duracionTotal(t);
  }

  DateTime? get fin {
    final t = turno;
    return t == null ? null : store.finTurno(t);
  }

  double get precio {
    final t = turno;
    return t == null ? 0 : store.precioTotal(t);
  }

  bool get esEditable => turno?.estado.esProgramado ?? false;

  void completar() {
    if (!esEditable) return;
    store.completarTurno(turnoId);
  }

  void cancelar() {
    if (!esEditable) return;
    store.cancelarTurno(turnoId);
  }
}
