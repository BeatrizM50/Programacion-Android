import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';

/// Error de negocio o de uso que se puede mostrar tal cual al productor.
class AppException implements Exception {
  const AppException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

bool esErrorDeRed(Object? error) =>
    error is SocketException ||
    error is TimeoutException ||
    error is http.ClientException;

String _mensajeDeCampos(Map<String, dynamic> response) {
  final campos = <String>[];
  final data = response['data'];
  if (data is Map) {
    for (final valor in data.values) {
      if (valor is Map) {
        final mensaje = valor['message'];
        if (mensaje is String && mensaje.trim().isNotEmpty) {
          campos.add(mensaje);
        }
      }
    }
  }
  return campos.toSet().join(' ');
}

/// Traduce excepciones del SDK / red a un texto útil en español.
String mensajeDeError(Object error) {
  if (error is AppException) return error.mensaje;

  if (error is ClientException) {
    final original = error.originalError;
    if (error.statusCode == 0 || esErrorDeRed(original)) {
      return 'No hay conexión con el servidor. Revisa tu red e inténtalo de nuevo.';
    }

    final mensaje = error.response['message'];
    if (mensaje is String && mensaje.trim().isNotEmpty) {
      return mensaje;
    }

    final detalle = _mensajeDeCampos(error.response);
    if (detalle.isNotEmpty) return detalle;

    if (error.statusCode == 401 || error.statusCode == 403) {
      return 'El servidor no permite esta operación.';
    }
    if (error.statusCode == 404) {
      return 'No se encontró la información solicitada.';
    }
    return 'El servidor rechazó la operación (código ${error.statusCode}).';
  }

  if (esErrorDeRed(error)) {
    return 'No hay conexión con el servidor. Revisa tu red e inténtalo de nuevo.';
  }

  return 'Ocurrió un error inesperado. Inténtalo de nuevo.';
}
