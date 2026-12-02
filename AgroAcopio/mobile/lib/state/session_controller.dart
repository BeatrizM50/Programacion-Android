import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../core/config.dart';
import '../core/errors.dart';
import '../data/agro_repository.dart';
import '../data/api_service.dart';
import '../data/descubridor_servidor.dart';
import '../data/models.dart';
import 'providers.dart';
import 'session_state.dart';

/// Controla la sesión del productor, la sincronización y el tiempo real.
class SessionController extends Notifier<SessionState> {
  Timer? _revision;
  Timer? _debounce;
  final List<Future<void> Function()> _suscripciones = [];
  final DescubridorServidor _descubridor = DescubridorServidor();
  bool _iniciado = false;
  bool _disposed = false;
  bool _servidorGuardado = false;
  bool _busquedaAutomaticaHecha = false;
  bool _buscandoServidor = false;

  AgroRepository get _repo => ref.read(repositoryProvider);
  ApiService get _api => ref.read(apiProvider);

  @override
  SessionState build() {
    ref.onDispose(() {
      _disposed = true;
      _revision?.cancel();
      _debounce?.cancel();
      for (final desinscribir in _suscripciones) {
        unawaited(desinscribir());
      }
      _suscripciones.clear();
    });
    return const SessionState();
  }

  void _emitir(SessionState nuevo) {
    if (!_disposed) state = nuevo;
  }

  /// Carga la sesión y la última copia local. No bloquea esperando la red.
  Future<void> iniciar() async {
    if (_iniciado) return;
    _iniciado = true;

    try {
      await _repo.iniciarCache();
      final servidorGuardado = await _repo.leerServidor();
      if (servidorGuardado != null && servidorGuardado.isNotEmpty) {
        _api.cambiarServidor(servidorGuardado);
        _servidorGuardado = true;
      }

      final snapshot = await _repo.leerCache();
      if (_disposed) return;

      if (snapshot != null) {
        _emitir(
          SessionState.fromSnapshot(
            snapshot,
            conexion: EstadoConexion.comprobando,
          ),
        );
        _iniciarRevision();
        unawaited(sincronizar());
      } else {
        _emitir(state.copyWith(cargando: false));
        unawaited(_comprobarConexion());
      }
    } catch (_) {
      _emitir(
        state.copyWith(
          cargando: false,
          mensaje: 'No se pudieron leer los datos guardados en el teléfono.',
        ),
      );
      unawaited(_comprobarConexion());
    }
  }

  Future<void> identificar(String codigoIngresado) async {
    final codigo = codigoIngresado.trim().toUpperCase();
    if (codigo.isEmpty) {
      throw const AppException('Escribe tu código de productor.');
    }

    _emitir(state.copyWith(sincronizando: true, mensaje: null));

    try {
      if (!await _api.hayConexion()) {
        _emitir(
          state.copyWith(
            conexion: EstadoConexion.sinConexion,
            sincronizando: false,
            mensaje: 'Sin conexión con el servidor. La primera vez debes identificarte con el servidor disponible.',
          ),
        );
        throw const AppException(
          'No hay conexión con el servidor. La primera vez debes identificarte con el servidor disponible.',
        );
      }

      final productor = await _repo.buscarProductor(codigo);
      if (productor == null) {
        throw AppException(
          'No existe un productor con el código $codigo. Revísalo con el centro.',
        );
      }

      final snapshot = await _repo.descargar(productor);
      await _repo.guardarCache(snapshot);
      _emitir(
        SessionState.fromSnapshot(snapshot, conexion: EstadoConexion.enLinea),
      );
      await _suscribir();
      _iniciarRevision();
    } on AppException {
      _emitir(state.copyWith(sincronizando: false));
      rethrow;
    } catch (error) {
      if (esErrorDeRed(error)) {
        _emitir(
          state.copyWith(
            conexion: EstadoConexion.sinConexion,
            sincronizando: false,
          ),
        );
      } else {
        _emitir(state.copyWith(sincronizando: false));
      }
      throw AppException(mensajeDeError(error));
    }
  }

  /// Prueba, guarda y aplica una dirección de servidor sin recompilar la app.
  Future<void> configurarServidor(String url) async {
    final normalizada = ApiService.normalizar(url);
    _emitir(state.copyWith(sincronizando: true, mensaje: null));

    try {
      if (!await _api.probarServidor(normalizada)) {
        final aviso =
            'No se pudo conectar con $normalizada. Revisa que el servidor esté encendido, '
            'que el teléfono esté en la misma red y que el firewall del PC permita el puerto '
            '${AppConfig.puertoServidor}.';
        _emitir(
          state.copyWith(
            conexion: EstadoConexion.sinConexion,
            sincronizando: false,
            mensaje: aviso,
          ),
        );
        throw AppException(aviso);
      }

      await _cancelarTiempoReal();
      _api.cambiarServidor(normalizada);
      _servidorGuardado = true;
      try {
        await _repo.guardarServidor(normalizada);
      } catch (_) {
        // Si no se puede guardar, igual queda activa durante esta sesión.
      }

      _emitir(
        state.copyWith(
          conexion: EstadoConexion.enLinea,
          sincronizando: false,
          mensaje: null,
        ),
      );

      if (state.productor != null) {
        await sincronizar();
      }
    } on AppException {
      _emitir(state.copyWith(sincronizando: false));
      rethrow;
    } catch (error) {
      _emitir(state.copyWith(sincronizando: false));
      throw AppException(mensajeDeError(error));
    }
  }

  /// Busca el servidor en la red local y, si lo encuentra, lo configura.
  Future<String?> buscarServidorEnRed() async {
    if (_buscandoServidor) return null;
    _buscandoServidor = true;
    _emitir(
      state.copyWith(
        sincronizando: true,
        mensaje: 'Buscando el servidor en la red local…',
      ),
    );
    try {
      final encontrado = await _descubridor.buscar(
        avisar: (texto) => _emitir(state.copyWith(mensaje: texto)),
      );
      if (encontrado == null) {
        _emitir(
          state.copyWith(
            sincronizando: false,
            mensaje:
                'No se encontró el servidor en la red. Revisa que el teléfono y el PC '
                'estén en la misma red Wi-Fi y escribe la dirección a mano.',
          ),
        );
        return null;
      }
      await configurarServidor(encontrado);
      return encontrado;
    } finally {
      _buscandoServidor = false;
    }
  }

  /// Descarga la información más reciente y actualiza la caché.
  Future<bool> sincronizar() async {
    final actual = state.productor;
    if (actual == null || state.sincronizando) return false;

    _emitir(state.copyWith(sincronizando: true));

    try {
      if (!await _api.hayConexion()) {
        _marcarSinConexion();
        return false;
      }

      final snapshot = await _repo.descargar(actual);
      await _repo.guardarCache(snapshot);
      _emitir(
        SessionState.fromSnapshot(snapshot, conexion: EstadoConexion.enLinea),
      );
      await _suscribir();
      return true;
    } catch (error) {
      if (esErrorDeRed(error)) {
        _marcarSinConexion(mensajeDeError(error));
      } else {
        _emitir(
          state.copyWith(sincronizando: false, mensaje: mensajeDeError(error)),
        );
      }
      return false;
    } finally {
      _emitir(state.copyWith(sincronizando: false));
    }
  }

  Future<Lote> anunciar({
    required String productoId,
    required double cantidadEstimada,
    required DateTime fechaPrevista,
    List<XFile> fotos = const [],
  }) async {
    final productor = state.productor;
    if (productor == null) {
      throw const AppException('No hay un productor identificado.');
    }

    try {
      if (!await _api.hayConexion()) {
        _marcarSinConexion();
        throw const AppException(
          'Necesitas conexión para anunciar una entrega. Vuelve a intentarlo cuando recuperes la red.',
        );
      }
      _emitir(state.copyWith(conexion: EstadoConexion.enLinea, mensaje: null));

      final lote = await _repo.crearLote(
        productorId: productor.id,
        productoId: productoId,
        cantidadEstimada: cantidadEstimada,
        fechaPrevista: fechaPrevista,
        fotos: fotos,
      );

      _emitir(
        state.copyWith(
          lotes: [lote, ...state.lotes.where((l) => l.id != lote.id)],
        ),
      );
      try {
        await _repo.guardarLote(lote);
      } catch (_) {
        // La próxima sincronización completa lo guardará.
      }
      unawaited(sincronizar());
      return lote;
    } on AppException {
      rethrow;
    } catch (error) {
      if (esErrorDeRed(error)) _marcarSinConexion();
      throw AppException(mensajeDeError(error));
    }
  }

  Future<Lote> cancelar(Lote lote) async {
    if (lote.estado != 'anunciado') {
      throw const AppException('Solo puedes cancelar un lote anunciado.');
    }

    try {
      if (!await _api.hayConexion()) {
        _marcarSinConexion();
        throw const AppException(
          'Necesitas conexión para cancelar el anuncio.',
        );
      }
      _emitir(state.copyWith(conexion: EstadoConexion.enLinea, mensaje: null));

      final actualizado = await _repo.cancelarLote(lote.id);
      _emitir(
        state.copyWith(
          lotes: [
            for (final elemento in state.lotes)
              if (elemento.id == actualizado.id) actualizado else elemento,
          ],
        ),
      );
      try {
        await _repo.guardarLote(actualizado);
      } catch (_) {
        // La próxima sincronización completa lo guardará.
      }
      unawaited(sincronizar());
      return actualizado;
    } on AppException {
      rethrow;
    } catch (error) {
      if (esErrorDeRed(error)) _marcarSinConexion();
      throw AppException(mensajeDeError(error));
    }
  }

  /// Actualiza la línea de tiempo de un lote al abrir su detalle.
  Future<void> refrescarEventos(String loteId) async {
    if (!state.enLinea) return;
    try {
      final eventos = await _repo.eventosDeLote(loteId);
      _emitir(state.copyWith(eventos: {...state.eventos, loteId: eventos}));
      try {
        await _repo.guardarEventos(loteId, eventos);
      } catch (_) {
        // La caché se actualizará en la próxima sincronización.
      }
    } catch (_) {
      // Se conserva la línea de tiempo conocida.
    }
  }

  Future<void> reanudar() async {
    if (state.productor == null) {
      await _comprobarConexion();
      return;
    }
    await sincronizar();
  }

  Future<void> cerrarSesion() async {
    _revision?.cancel();
    _revision = null;
    _debounce?.cancel();
    _debounce = null;

    await _cancelarTiempoReal();
    try {
      await _repo.limpiarCache();
    } catch (_) {
      // Si falla el borrado local, la sesión igualmente se cierra.
    }

    _emitir(const SessionState(cargando: false));
    unawaited(_comprobarConexion());
  }

  Future<void> _comprobarConexion() async {
    var disponible = await _api.hayConexion();

    if (!disponible && !_servidorGuardado) {
      disponible = await _probarCandidatos();
    }

    if (!disponible && !_servidorGuardado && !_busquedaAutomaticaHecha) {
      _busquedaAutomaticaHecha = true;
      _emitir(
        state.copyWith(mensaje: 'Buscando el servidor en la red local…'),
      );
      final encontrado = await _descubridor.buscar();
      if (encontrado != null) {
        _api.cambiarServidor(encontrado);
        _servidorGuardado = true;
        try {
          await _repo.guardarServidor(encontrado);
        } catch (_) {
          // Se usará durante esta sesión aunque no se pueda guardar.
        }
        disponible = true;
      }
    }

    if (_disposed) return;
    _emitir(
      state.copyWith(
        conexion: disponible
            ? EstadoConexion.enLinea
            : EstadoConexion.sinConexion,
        mensaje: disponible
            ? null
            : 'Sin conexión con el servidor. Revisa tu red o toca «Configurar servidor».',
      ),
    );
  }

  /// Prueba las direcciones conocidas (emulador y equipo local).
  Future<bool> _probarCandidatos() async {
    final probados = <String>{};
    for (final candidato in AppConfig.servidoresCandidatos) {
      final url = ApiService.normalizar(candidato);
      if (!probados.add(url)) continue;
      if (await _api.probarServidor(url, espera: const Duration(seconds: 2))) {
        _api.cambiarServidor(url);
        _servidorGuardado = true;
        try {
          await _repo.guardarServidor(url);
        } catch (_) {
          // Se usará durante esta sesión aunque no se pueda guardar.
        }
        return true;
      }
    }
    return false;
  }

  void _marcarSinConexion([String? mensaje]) {
    _emitir(
      state.copyWith(
        conexion: EstadoConexion.sinConexion,
        mensaje: mensaje ?? 'Sin conexión. Se muestran los últimos datos guardados en el teléfono.',
      ),
    );
  }

  void _iniciarRevision() {
    _revision?.cancel();
    _revision = Timer.periodic(
      AppConfig.intervaloRevision,
      (_) => unawaited(_revisarConexion()),
    );
  }

  Future<void> _revisarConexion() async {
    if (_disposed || state.productor == null || state.sincronizando) return;

    final disponible = await _api.hayConexion();
    if (!disponible) {
      if (state.conexion != EstadoConexion.sinConexion) {
        _marcarSinConexion();
      }
      return;
    }

    if (state.conexion != EstadoConexion.enLinea) {
      await sincronizar();
      return;
    }

    if (_suscripciones.isEmpty || _api.pb.realtime.clientId.isEmpty) {
      await _suscribir();
    }
  }

  Future<void> _suscribir() async {
    final productor = state.productor;
    if (productor == null || _disposed) return;
    if (_suscripciones.isNotEmpty && _api.pb.realtime.clientId.isNotEmpty) {
      return;
    }

    await _cancelarTiempoReal();

    try {
      final filtro = _api.pb.filter('productor = {:productor}', {
        'productor': productor.id,
      });

      _suscripciones.add(
        await _api.pb
            .collection('lotes')
            .subscribe('*', (_) => _programarSincronizacion(), filter: filtro),
      );
      _suscripciones.add(
        await _api.pb
            .collection('pagos')
            .subscribe('*', (_) => _programarSincronizacion(), filter: filtro),
      );
    } catch (_) {
      await _cancelarTiempoReal();
    }
  }

  Future<void> _cancelarTiempoReal() async {
    final actuales = List<Future<void> Function()>.of(_suscripciones);
    _suscripciones.clear();
    for (final desinscribir in actuales) {
      try {
        await desinscribir();
      } catch (_) {
        // La conexión ya pudo haberse cerrado.
      }
    }
    try {
      await _api.pb.realtime.unsubscribe();
    } catch (_) {
      // Sin suscripciones activas.
    }
  }

  void _programarSincronizacion() {
    _debounce?.cancel();
    _debounce = Timer(AppConfig.esperaReintento, () {
      if (state.productor != null && !state.sincronizando) {
        unawaited(sincronizar());
      }
    });
  }
}
