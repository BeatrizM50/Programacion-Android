import 'package:flutter/foundation.dart';

import '../data/app_store.dart';

/// Base de los ViewModels. Reenvía las notificaciones del [AppStore] para que
/// las vistas se refresquen cuando cambian los datos.
abstract class ViewModelBase extends ChangeNotifier {
  ViewModelBase(this.store) {
    store.addListener(_reaccionar);
  }

  @protected
  final AppStore store;

  void _reaccionar() => notifyListeners();

  @override
  void dispose() {
    store.removeListener(_reaccionar);
    super.dispose();
  }
}
