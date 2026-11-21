import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../data/modelos/consultas.dart';
import '../data/providers.dart';

final resumenReportesProvider =
    StreamProvider.autoDispose<ResumenReportes>((ref) {
      return ref.watch(tallerRepositorioProvider).watchResumenReportes();
    });

final tecnicosProvider = StreamProvider.autoDispose<List<Tecnico>>((ref) {
  return ref.watch(tallerRepositorioProvider).watchTecnicos();
});
