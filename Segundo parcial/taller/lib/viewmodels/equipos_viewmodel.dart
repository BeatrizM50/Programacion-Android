import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/modelos/consultas.dart';
import '../data/providers.dart';

/// ViewModel de la pantalla de equipos: mantiene el texto de búsqueda.
class BusquedaEquiposNotifier extends Notifier<String> {
  @override
  String build() => '';

  void actualizar(String valor) => state = valor;

  void limpiar() => state = '';
}

final busquedaEquiposProvider =
    NotifierProvider<BusquedaEquiposNotifier, String>(
      BusquedaEquiposNotifier.new,
    );

final equiposProvider =
    StreamProvider.autoDispose<List<EquipoConCliente>>((ref) {
      final busqueda = ref.watch(busquedaEquiposProvider);
      return ref
          .watch(tallerRepositorioProvider)
          .watchEquipos(busqueda: busqueda);
    });

final equipoDetalleProvider =
    StreamProvider.autoDispose.family<EquipoDetalle?, int>((ref, equipoId) {
      return ref.watch(tallerRepositorioProvider).watchEquipo(equipoId);
    });

final historialClienteProvider =
    StreamProvider.autoDispose.family<HistorialCliente?, int>((
      ref,
      clienteId,
    ) {
      return ref
          .watch(tallerRepositorioProvider)
          .watchHistorialCliente(clienteId);
    });
