import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../data/modelos/consultas.dart';
import '../data/providers.dart';

final detalleOrdenProvider =
    StreamProvider.autoDispose.family<DetalleOrden?, int>((ref, ordenId) {
      return ref.watch(tallerRepositorioProvider).watchDetalleOrden(ordenId);
    });

final tecnicosActivosProvider =
    StreamProvider.autoDispose<List<Tecnico>>((ref) {
      return ref
          .watch(tallerRepositorioProvider)
          .watchTecnicos(soloActivos: true);
    });

final repuestosDisponiblesProvider =
    StreamProvider.autoDispose<List<Repuesto>>((ref) {
      return ref.watch(tallerRepositorioProvider).watchRepuestos();
    });
