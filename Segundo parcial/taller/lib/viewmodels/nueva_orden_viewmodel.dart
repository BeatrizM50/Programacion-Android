import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/modelos/consultas.dart';
import '../data/providers.dart';
import '../data/repositorios/taller_repositorio.dart';
import '../domain/tipo_equipo.dart';

/// Estado del formulario de una nueva visita.
class EstadoFormularioOrden {
  const EstadoFormularioOrden({this.guardando = false, this.error});

  final bool guardando;
  final String? error;
}

class NuevaOrdenViewModel extends Notifier<EstadoFormularioOrden> {
  @override
  EstadoFormularioOrden build() => const EstadoFormularioOrden();

  Future<bool> registrarNueva({
    required String nombreCliente,
    required String telefono,
    required TipoEquipo tipo,
    required String marca,
    required String modelo,
    required String numeroSerie,
    required String fallaReportada,
  }) {
    return _ejecutar(
      () => ref
          .read(tallerRepositorioProvider)
          .registrarOrdenNueva(
            nombreCliente: nombreCliente,
            telefono: telefono,
            tipo: tipo,
            marca: marca,
            modelo: modelo,
            numeroSerie: numeroSerie,
            fallaReportada: fallaReportada,
          ),
    );
  }

  Future<bool> registrarExistente({
    required int equipoId,
    required String fallaReportada,
  }) {
    return _ejecutar(
      () => ref
          .read(tallerRepositorioProvider)
          .registrarOrdenEquipoExistente(
            equipoId: equipoId,
            fallaReportada: fallaReportada,
          ),
    );
  }

  void limpiarError() {
    if (state.error != null || state.guardando) {
      state = const EstadoFormularioOrden();
    }
  }

  Future<bool> _ejecutar(Future<Object?> Function() accion) async {
    state = const EstadoFormularioOrden(guardando: true);
    try {
      await accion();
      state = const EstadoFormularioOrden();
      return true;
    } on ErrorTaller catch (error) {
      state = EstadoFormularioOrden(error: error.mensaje);
      return false;
    } catch (error) {
      state = EstadoFormularioOrden(
        error: 'No se pudo guardar la orden: $error',
      );
      return false;
    }
  }
}

final nuevaOrdenViewModelProvider =
    NotifierProvider<NuevaOrdenViewModel, EstadoFormularioOrden>(
      NuevaOrdenViewModel.new,
    );

/// Búsqueda dentro del selector de equipos existentes.
class BusquedaEquipoSeleccionNotifier extends Notifier<String> {
  @override
  String build() => '';

  void actualizar(String valor) => state = valor;
}

final busquedaEquipoSeleccionProvider =
    NotifierProvider<BusquedaEquipoSeleccionNotifier, String>(
      BusquedaEquipoSeleccionNotifier.new,
    );

final equiposParaSeleccionProvider =
    StreamProvider.autoDispose.family<List<EquipoConCliente>, String>((
      ref,
      busqueda,
    ) {
      return ref.watch(tallerRepositorioProvider).watchEquipos(
        busqueda: busqueda,
      );
    });
