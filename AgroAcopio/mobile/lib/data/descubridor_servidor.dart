import 'dart:io';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../core/config.dart';

/// Busca en la red local un servidor PocketBase de AgroAcopio.
///
/// Se usa cuando el teléfono no logra conectar con la dirección guardada
/// (por ejemplo, porque cambió la IP del PC o se trabó en otra red).
class DescubridorServidor {
  /// Direcciones que se prueban primero (emulador y equipo local).
  static const List<String> _fijas = ['10.0.2.2', '127.0.0.1'];

  /// Máximo de equipos que se comprueban a la vez.
  static const int _paralelo = 32;

  /// Busca un servidor en la red del teléfono y devuelve su URL.
  ///
  /// [avisar] recibe un texto de progreso para mostrarlo en pantalla.
  Future<String?> buscar({
    Duration espera = const Duration(milliseconds: 350),
    void Function(String)? avisar,
  }) async {
    final hosts = <String>[];
    final vistos = <String>{};

    void agregar(String host) {
      if (vistos.add(host)) hosts.add(host);
    }

    for (final host in _fijas) {
      agregar(host);
    }

    // Se recorren las redes /24 de cada interfaz del teléfono. Así se cubre
    // tanto el Wi-Fi del centro como un punto de acceso compartido.
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final interfaz in interfaces) {
        for (final direccion in interfaz.addresses) {
          final partes = direccion.address.split('.');
          if (partes.length != 4) continue;
          if (direccion.address.startsWith('169.254.')) continue;
          final prefijo = partes.take(3).join('.');
          for (var n = 1; n <= 254; n++) {
            agregar('$prefijo.$n');
          }
        }
      }
    } catch (_) {
      // Si el sistema no deja leer las interfaces, se usan solo las fijas.
    }

    // Primero las direcciones conocidas, para responder rápido en el emulador.
    for (final host in hosts.take(_fijas.length)) {
      avisar?.call('Probando $host…');
      if (await _responder(host, espera)) {
        return 'http://$host:${AppConfig.puertoServidor}';
      }
    }

    final resto = hosts.skip(_fijas.length).toList();
    for (var i = 0; i < resto.length; i += _paralelo) {
      final grupo = resto.sublist(i, math.min(i + _paralelo, resto.length));
      avisar?.call('Buscando en la red… ${math.min(i + _paralelo, resto.length)} de ${resto.length}');
      final resultados = await Future.wait(
        grupo.map((host) async => await _responder(host, espera) ? host : null),
      );
      for (final host in resultados) {
        if (host != null) {
          return 'http://$host:${AppConfig.puertoServidor}';
        }
      }
    }

    return null;
  }

  Future<bool> _responder(String host, Duration espera) async {
    try {
      final respuesta = await http
          .get(
            Uri.parse(
              'http://$host:${AppConfig.puertoServidor}/api/health',
            ),
          )
          .timeout(espera);
      return respuesta.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
