import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../data/providers.dart';

/// ViewModel del inventario: búsqueda por nombre o código.
class BusquedaRepuestosNotifier extends Notifier<String> {
  @override
  String build() => '';

  void actualizar(String valor) => state = valor;

  void limpiar() => state = '';
}

final busquedaRepuestosProvider =
    NotifierProvider<BusquedaRepuestosNotifier, String>(
      BusquedaRepuestosNotifier.new,
    );

final repuestosProvider = StreamProvider.autoDispose<List<Repuesto>>((ref) {
  final busqueda = ref.watch(busquedaRepuestosProvider).trim().toLowerCase();
  return ref.watch(tallerRepositorioProvider).watchRepuestos().map((repuestos) {
    if (busqueda.isEmpty) return repuestos;
    return repuestos
        .where(
          (repuesto) =>
              repuesto.nombre.toLowerCase().contains(busqueda) ||
              repuesto.codigo.toLowerCase().contains(busqueda),
        )
        .toList(growable: false);
  });
});

final repuestosPorAgotarseProvider =
    StreamProvider.autoDispose<List<Repuesto>>((ref) {
      return ref.watch(tallerRepositorioProvider).watchRepuestosPorAgotarse();
    });
