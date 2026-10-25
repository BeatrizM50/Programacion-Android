import 'package:flutter/material.dart';

import 'view_model_base.dart';

/// ViewModel del tema global (sistema, claro u oscuro).
class TemaViewModel extends ViewModelBase {
  TemaViewModel(super.store);

  ThemeMode get modo => store.themeMode;

  bool get esOscuro => store.themeMode == ThemeMode.dark;

  void cambiar(ThemeMode modo) => store.setThemeMode(modo);

  /// Alterna entre claro y oscuro (usado por el botón de la barra superior).
  void alternar() {
    final brillo = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    final actual = store.themeMode == ThemeMode.system
        ? (brillo == Brightness.dark ? ThemeMode.dark : ThemeMode.light)
        : store.themeMode;
    cambiar(actual == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }

  static String etiqueta(ThemeMode modo) => switch (modo) {
    ThemeMode.system => 'Sistema',
    ThemeMode.light => 'Claro',
    ThemeMode.dark => 'Oscuro',
  };

  static IconData icono(ThemeMode modo) => switch (modo) {
    ThemeMode.system => Icons.phone_iphone,
    ThemeMode.light => Icons.light_mode_outlined,
    ThemeMode.dark => Icons.dark_mode_outlined,
  };
}
