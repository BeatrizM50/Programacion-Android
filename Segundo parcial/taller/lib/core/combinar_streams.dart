import 'dart:async';

/// Combina dos o más streams en uno solo, emitiendo un nuevo valor cada vez que
/// cualquiera de los streams originales emite (siempre que todos hayan emitido
/// al menos una vez).
///
/// Se usa para construir el detalle de una orden a partir de varias consultas
/// reactivas de Drift (orden, trabajos y repuestos) sin agregar dependencias.
Stream<R> combinar2<A, B, R>(
  Stream<A> primero,
  Stream<B> segundo,
  R Function(A primero, B segundo) construir,
) {
  late StreamController<R> controller;
  final suscripciones = <StreamSubscription<Object?>>[];
  A? valorA;
  B? valorB;
  var listoA = false;
  var listoB = false;

  void emitir() {
    if (listoA && listoB && !controller.isClosed) {
      controller.add(construir(valorA as A, valorB as B));
    }
  }

  controller = StreamController<R>(
    onListen: () {
      suscripciones.add(
        primero.listen(
          (valor) {
            valorA = valor;
            listoA = true;
            emitir();
          },
          onError: controller.addError,
        ),
      );
      suscripciones.add(
        segundo.listen(
          (valor) {
            valorB = valor;
            listoB = true;
            emitir();
          },
          onError: controller.addError,
        ),
      );
    },
    onCancel: () async {
      for (final suscripcion in suscripciones) {
        await suscripcion.cancel();
      }
      suscripciones.clear();
    },
  );

  return controller.stream;
}

Stream<R> combinar3<A, B, C, R>(
  Stream<A> primero,
  Stream<B> segundo,
  Stream<C> tercero,
  R Function(A primero, B segundo, C tercero) construir,
) {
  late StreamController<R> controller;
  final suscripciones = <StreamSubscription<Object?>>[];
  A? valorA;
  B? valorB;
  C? valorC;
  var listoA = false;
  var listoB = false;
  var listoC = false;

  void emitir() {
    if (listoA && listoB && listoC && !controller.isClosed) {
      controller.add(construir(valorA as A, valorB as B, valorC as C));
    }
  }

  controller = StreamController<R>(
    onListen: () {
      suscripciones.add(
        primero.listen(
          (valor) {
            valorA = valor;
            listoA = true;
            emitir();
          },
          onError: controller.addError,
        ),
      );
      suscripciones.add(
        segundo.listen(
          (valor) {
            valorB = valor;
            listoB = true;
            emitir();
          },
          onError: controller.addError,
        ),
      );
      suscripciones.add(
        tercero.listen(
          (valor) {
            valorC = valor;
            listoC = true;
            emitir();
          },
          onError: controller.addError,
        ),
      );
    },
    onCancel: () async {
      for (final suscripcion in suscripciones) {
        await suscripcion.cancel();
      }
      suscripciones.clear();
    },
  );

  return controller.stream;
}

Stream<R> combinar4<A, B, C, D, R>(
  Stream<A> primero,
  Stream<B> segundo,
  Stream<C> tercero,
  Stream<D> cuarto,
  R Function(A primero, B segundo, C tercero, D cuarto) construir,
) {
  late StreamController<R> controller;
  final suscripciones = <StreamSubscription<Object?>>[];
  A? valorA;
  B? valorB;
  C? valorC;
  D? valorD;
  var listoA = false;
  var listoB = false;
  var listoC = false;
  var listoD = false;

  void emitir() {
    if (listoA && listoB && listoC && listoD && !controller.isClosed) {
      controller.add(
        construir(valorA as A, valorB as B, valorC as C, valorD as D),
      );
    }
  }

  controller = StreamController<R>(
    onListen: () {
      suscripciones.add(
        primero.listen(
          (valor) {
            valorA = valor;
            listoA = true;
            emitir();
          },
          onError: controller.addError,
        ),
      );
      suscripciones.add(
        segundo.listen(
          (valor) {
            valorB = valor;
            listoB = true;
            emitir();
          },
          onError: controller.addError,
        ),
      );
      suscripciones.add(
        tercero.listen(
          (valor) {
            valorC = valor;
            listoC = true;
            emitir();
          },
          onError: controller.addError,
        ),
      );
      suscripciones.add(
        cuarto.listen(
          (valor) {
            valorD = valor;
            listoD = true;
            emitir();
          },
          onError: controller.addError,
        ),
      );
    },
    onCancel: () async {
      for (final suscripcion in suscripciones) {
        await suscripcion.cancel();
      }
      suscripciones.clear();
    },
  );

  return controller.stream;
}
