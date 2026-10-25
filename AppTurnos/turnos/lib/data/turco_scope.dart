import 'package:flutter/widgets.dart';

import 'app_store.dart';

/// Expone el [AppStore] a todo el árbol de widgets.
///
/// Al ser un [InheritedNotifier] los dependientes se reconstruyen cuando el
/// almacén notifica cambios, aunque las pantallas suelen escuchar a su propio
/// ViewModel con [ListenableBuilder].
class TurcoScope extends InheritedNotifier<AppStore> {
  const TurcoScope({super.key, required AppStore store, required super.child})
    : super(notifier: store);

  static AppStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TurcoScope>();
    assert(scope != null, 'No se encontró TurcoScope en el árbol de widgets');
    return scope!.notifier!;
  }
}
