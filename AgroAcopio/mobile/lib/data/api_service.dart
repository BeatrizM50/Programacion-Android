import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:pocketbase/pocketbase.dart';

import '../core/config.dart';
import '../core/formato.dart';
import 'models.dart';
import 'snapshot.dart';

/// Acceso al servidor PocketBase con el SDK oficial de Dart.
///
/// Los cálculos (peso neto, valor, vencimiento, existencias y saldos) NO se
/// hacen aquí: el servidor los añade a los registros y la app solo los muestra.
class ApiService {
  ApiService({String? baseUrl})
    : _pb = PocketBase(normalizar(baseUrl ?? AppConfig.apiUrl));

  PocketBase _pb;

  PocketBase get pb => _pb;

  static const Duration _espera = Duration(seconds: 15);

  String get baseUrl => _pb.baseURL.replaceAll(RegExp(r'/$'), '');

  /// Deja la dirección en un formato válido (`http://host:8090`).
  static String normalizar(String texto) {
    var url = texto.trim();
    if (url.isEmpty) return AppConfig.apiUrl;
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }

    final uri = Uri.tryParse(url);
    if (uri != null && uri.host.isNotEmpty && !uri.hasPort) {
      url = '${uri.scheme}://${uri.host}:${AppConfig.puertoServidor}';
    }

    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  /// Cambia el servidor sin reiniciar la app.
  void cambiarServidor(String url) {
    final limpia = normalizar(url);
    if (limpia == baseUrl) return;
    try {
      unawaited(_pb.realtime.unsubscribe());
    } catch (_) {
      // No había suscripciones activas.
    }
    _pb = PocketBase(limpia);
  }

  /// Comprueba si en [url] hay un PocketBase respondiendo.
  Future<bool> probarServidor(
    String url, {
    Duration espera = const Duration(seconds: 3),
  }) async {
    try {
      final respuesta = await http
          .get(Uri.parse('${normalizar(url)}/api/health'))
          .timeout(espera);
      return respuesta.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> hayConexion() =>
      probarServidor(baseUrl, espera: const Duration(seconds: 5));

  Future<Productor?> buscarProductorPorCodigo(String codigo) async {
    try {
      final registro = await pb
          .collection('productores')
          .getFirstListItem(pb.filter('codigo = {:codigo}', {'codigo': codigo}))
          .timeout(_espera);
      return Productor.fromJson(registro.data);
    } on ClientException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Descarga todo lo que el productor necesita para usar la app.
  Future<SnapshotDatos> cargarDatos(Productor productorBase) async {
    final productor = Productor.fromJson(
      (await pb
              .collection('productores')
              .getOne(productorBase.id)
              .timeout(_espera))
          .data,
    );

    final lotes =
        (await pb
                .collection('lotes')
                .getFullList(
                  filter: pb.filter('productor = {:productor}', {
                    'productor': productor.id,
                  }),
                  sort: '-created',
                  expand: 'producto',
                )
                .timeout(_espera))
            .map((registro) => Lote.fromJson(registro.data))
            .toList();

    final pagos =
        (await pb
                .collection('pagos')
                .getFullList(
                  filter: pb.filter('productor = {:productor}', {
                    'productor': productor.id,
                  }),
                  sort: '-fecha',
                )
                .timeout(_espera))
            .map((registro) => Pago.fromJson(registro.data))
            .toList();

    final productos =
        (await pb
                .collection('productos')
                .getFullList(sort: 'nombre')
                .timeout(_espera))
            .map((registro) => Producto.fromJson(registro.data))
            .toList();

    final configuracion = Configuracion.fromJson(
      await pb
          .send<Map<String, dynamic>>('/api/agroacopio/configuracion')
          .timeout(_espera),
    );

    final eventos = <String, List<Evento>>{};
    final registrosEventos = await pb
        .collection('eventos')
        .getFullList(
          filter: pb.filter('productor = {:productor}', {
            'productor': productor.id,
          }),
          sort: '-fecha',
        )
        .timeout(_espera);
    for (final registro in registrosEventos) {
      final evento = Evento.fromJson(registro.data);
      eventos.putIfAbsent(evento.lote, () => []).add(evento);
    }
    for (final lista in eventos.values) {
      lista.sort((a, b) => a.fecha.compareTo(b.fecha));
    }

    return SnapshotDatos(
      productor: productor,
      lotes: lotes,
      pagos: pagos,
      productos: productos,
      configuracion: configuracion,
      eventos: eventos,
      ultimaSincronizacion: DateTime.now(),
    );
  }

  Future<Lote> crearLote({
    required String productorId,
    required String productoId,
    required double cantidadEstimada,
    required DateTime fechaPrevista,
    List<XFile> fotos = const [],
  }) async {
    final archivos = <http.MultipartFile>[];
    for (final foto in fotos.take(AppConfig.maxFotosAnuncio)) {
      archivos.add(
        await http.MultipartFile.fromPath(
          'fotos',
          foto.path,
          contentType: _tipoImagen(foto.path),
        ),
      );
    }

    final registro = await pb
        .collection('lotes')
        .create(
          body: {
            'productor': productorId,
            'producto': productoId,
            'cantidad_estimada': cantidadEstimada,
            'fecha_prevista': aFechaPocketBase(fechaPrevista),
          },
          files: archivos,
          expand: 'producto',
        )
        .timeout(const Duration(seconds: 60));

    return Lote.fromJson(registro.data);
  }

  Future<Lote> cancelarLote(String loteId) async {
    final registro = await pb
        .collection('lotes')
        .update(loteId, body: {'estado': 'cancelado'}, expand: 'producto')
        .timeout(_espera);
    return Lote.fromJson(registro.data);
  }

  Future<List<Evento>> eventosDeLote(String loteId) async {
    final registros = await pb
        .collection('eventos')
        .getFullList(
          filter: pb.filter('lote = {:lote}', {'lote': loteId}),
          sort: '-fecha',
        )
        .timeout(_espera);
    final eventos =
        registros.map((registro) => Evento.fromJson(registro.data)).toList()
          ..sort((a, b) => a.fecha.compareTo(b.fecha));
    return eventos;
  }

  http.MediaType _tipoImagen(String ruta) {
    final minuscula = ruta.toLowerCase();
    if (minuscula.endsWith('.png')) return http.MediaType('image', 'png');
    if (minuscula.endsWith('.webp')) return http.MediaType('image', 'webp');
    return http.MediaType('image', 'jpeg');
  }
}
