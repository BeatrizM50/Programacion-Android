import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'database/app_database.dart';
import 'repositorios/taller_repositorio.dart';

/// Única instancia de la base de datos para toda la aplicación.
final databaseProvider = Provider<AppDatabase>((ref) {
  final baseDatos = AppDatabase();
  ref.onDispose(baseDatos.close);
  return baseDatos;
});

/// Punto de entrada de la capa de datos para los ViewModels.
final tallerRepositorioProvider = Provider<TallerRepositorio>((ref) {
  return TallerRepositorio(ref.watch(databaseProvider));
});
