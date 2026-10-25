import '../models/cliente.dart';
import '../models/enums.dart';
import '../utils/formato.dart';
import 'view_model_base.dart';

/// ViewModel de la pantalla Clientes: búsqueda, filtros y altas.
class ClientesViewModel extends ViewModelBase {
  ClientesViewModel(super.store);

  String _busqueda = '';
  Genero? _genero;

  String get busqueda => _busqueda;

  /// Filtro por género; null representa "Todos".
  Genero? get genero => _genero;

  /// Clientes que cumplen la búsqueda (sin acentos ni mayúsculas) y el filtro.
  List<Cliente> get clientes {
    final termino = Formato.normalizar(_busqueda.trim());
    final lista = store.clientes.where((c) {
      if (_genero != null && c.genero != _genero) return false;
      if (termino.isEmpty) return true;
      final nombre = Formato.normalizar(c.nombre);
      return nombre.contains(termino) || c.telefono.contains(termino);
    }).toList();
    lista.sort((a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));
    return lista;
  }

  bool get hayClientes => store.clientes.isNotEmpty;

  int get total => store.clientes.length;

  int get totalMujeres =>
      store.clientes.where((c) => c.genero == Genero.mujer).length;

  int get totalHombres =>
      store.clientes.where((c) => c.genero == Genero.hombre).length;

  int turnosDe(Cliente cliente) => store.turnosDeCliente(cliente.id).length;

  Cliente? porId(String id) => store.clientePorId(id);

  bool tieneTurnosProgramados(Cliente cliente) =>
      store.turnosProgramadosDeCliente(cliente.id) > 0;

  /// Cantidad de turnos programados del cliente (bloquean el borrado).
  int turnosProgramadosDe(Cliente cliente) =>
      store.turnosProgramadosDeCliente(cliente.id);

  void buscar(String valor) {
    _busqueda = valor;
    notifyListeners();
  }

  void filtrarPorGenero(Genero? nuevo) {
    _genero = nuevo;
    notifyListeners();
  }

  bool telefonoEnUso(String telefono, {String? exceptoId}) =>
      store.telefonoEnUso(telefono, exceptoId: exceptoId);

  Cliente agregar({
    required String nombre,
    required String telefono,
    required Genero genero,
    String? correo,
  }) {
    final cliente = store.agregarCliente(
      nombre: nombre,
      telefono: telefono,
      genero: genero,
      correo: correo,
    );
    return cliente;
  }

  void actualizar(
    String id, {
    required String nombre,
    required String telefono,
    required Genero genero,
    String? correo,
  }) {
    store.actualizarCliente(
      id,
      nombre: nombre,
      telefono: telefono,
      genero: genero,
      correo: correo,
    );
  }

  /// Devuelve false si el cliente tiene turnos programados y no puede eliminarse.
  bool eliminar(String id) => store.eliminarCliente(id);
}
