import '../models/enums.dart';
import '../models/servicio.dart';
import 'view_model_base.dart';

/// ViewModel de la pantalla Servicios.
class ServiciosViewModel extends ViewModelBase {
  ServiciosViewModel(super.store);

  CategoriaServicio? _categoria;
  Publico? _publico;

  /// Categoría seleccionada; null representa "Todas".
  CategoriaServicio? get categoria => _categoria;

  /// Público seleccionado; null representa "Todos".
  Publico? get publico => _publico;

  List<Servicio> get servicios {
    return store.servicios.where((s) {
      if (_categoria != null && s.categoria != _categoria) return false;
      if (_publico != null && s.publico != _publico) return false;
      return true;
    }).toList();
  }

  bool get hayResultados => servicios.isNotEmpty;

  void filtrarCategoria(CategoriaServicio? nueva) {
    _categoria = _categoria == nueva ? null : nueva;
    notifyListeners();
  }

  void filtrarPublico(Publico? nuevo) {
    _publico = nuevo;
    notifyListeners();
  }

  /// Columnas de la cuadrícula según el ancho disponible.
  static int columnasPara(double ancho) {
    if (ancho < 600) return 2;
    if (ancho <= 840) return 3;
    return 4;
  }
}
