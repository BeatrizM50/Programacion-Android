import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/modelos/consultas.dart';
import '../data/providers.dart';
import '../domain/estado_orden.dart';

/// ViewModel del listado de órdenes: mantiene el filtro por estado.
class FiltroOrdenesNotifier extends Notifier<EstadoOrden?> {
  @override
  EstadoOrden? build() => null;

  void seleccionar(EstadoOrden? estado) => state = estado;
}

final filtroOrdenesProvider =
    NotifierProvider<FiltroOrdenesNotifier, EstadoOrden?>(
      FiltroOrdenesNotifier.new,
    );

final ordenesProvider = StreamProvider.autoDispose<List<OrdenResumen>>((ref) {
  final filtro = ref.watch(filtroOrdenesProvider);
  return ref.watch(tallerRepositorioProvider).watchOrdenes(estado: filtro);
});

/// Cantidad de órdenes por estado, para mostrar los contadores en los filtros.
final conteosOrdenesProvider =
    StreamProvider.autoDispose<Map<EstadoOrden, int>>((ref) {
      return ref.watch(tallerRepositorioProvider).watchOrdenes().map((ordenes) {
        final conteos = {for (final estado in EstadoOrden.values) estado: 0};
        for (final orden in ordenes) {
          conteos[orden.estado] = (conteos[orden.estado] ?? 0) + 1;
        }
        return conteos;
      });
    });
