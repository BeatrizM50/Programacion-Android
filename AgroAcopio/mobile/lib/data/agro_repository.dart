import 'package:image_picker/image_picker.dart';
import 'package:pocketbase/pocketbase.dart';

import 'api_service.dart';
import 'local_cache.dart';
import 'models.dart';
import 'snapshot.dart';

/// Punto único de acceso a los datos: servidor PocketBase o copia local.
class AgroRepository {
  AgroRepository({required this.api, required this.cache});

  final ApiService api;
  final LocalCache cache;

  PocketBase get pb => api.pb;
  String get baseUrl => api.baseUrl;

  Future<void> iniciarCache() => cache.init();

  Future<SnapshotDatos?> leerCache() => cache.leerSnapshot();

  Future<void> guardarCache(SnapshotDatos snapshot) =>
      cache.guardarSnapshot(snapshot, codigo: snapshot.productor.codigo);

  Future<void> guardarLote(Lote lote) => cache.guardarLote(lote);

  Future<void> guardarEventos(String loteId, List<Evento> eventos) =>
      cache.guardarEventos(loteId, eventos);

  Future<void> limpiarCache() => cache.limpiarTodo();

  Future<String?> leerServidor() => cache.leerServidor();

  Future<void> guardarServidor(String url) => cache.guardarServidor(url);

  Future<bool> hayConexion() => api.hayConexion();

  Future<Productor?> buscarProductor(String codigo) =>
      api.buscarProductorPorCodigo(codigo);

  Future<SnapshotDatos> descargar(Productor productor) =>
      api.cargarDatos(productor);

  Future<Lote> crearLote({
    required String productorId,
    required String productoId,
    required double cantidadEstimada,
    required DateTime fechaPrevista,
    List<XFile> fotos = const [],
  }) => api.crearLote(
    productorId: productorId,
    productoId: productoId,
    cantidadEstimada: cantidadEstimada,
    fechaPrevista: fechaPrevista,
    fotos: fotos,
  );

  Future<Lote> cancelarLote(String loteId) => api.cancelarLote(loteId);

  Future<List<Evento>> eventosDeLote(String loteId) =>
      api.eventosDeLote(loteId);
}
