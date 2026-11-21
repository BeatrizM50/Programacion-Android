import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Modo de tema elegido por el usuario. Arranca siguiendo la configuración del
/// sistema y puede alternarse manualmente desde la pantalla de órdenes.
final temaProvider = NotifierProvider<TemaNotifier, ThemeMode>(
  TemaNotifier.new,
);

class TemaNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Cambia al modo opuesto al que se está viendo en este momento.
  void alternar(Brightness brilloActual) {
    state = brilloActual == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
  }
}
