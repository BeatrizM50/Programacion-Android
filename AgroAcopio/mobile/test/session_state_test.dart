import 'package:flutter_test/flutter_test.dart';

import 'package:agroacopio_mobile/data/models.dart';
import 'package:agroacopio_mobile/state/session_state.dart';

Productor _productor({double saldo = 250.75}) => Productor.fromJson({
  'id': 'p1',
  'codigo': 'P-001',
  'nombre': 'Ana Pérez',
  'total_acreditado': 1250.75,
  'total_pagado': 1000,
  'saldo': saldo,
});

Lote _lote(String id, String created, {String estado = 'anunciado'}) =>
    Lote.fromJson({
      'id': id,
      'codigo': id.toUpperCase(),
      'estado': estado,
      'created': created,
    });

Evento _evento(String id, String fecha) => Evento(
  id: id,
  lote: 'lote1',
  productor: 'p1',
  estadoAnterior: '',
  estadoNuevo: 'anunciado',
  fecha: fecha,
  detalle: '',
  datos: const {},
);

void main() {
  group('SessionState', () {
    test('expone los totales del productor', () {
      final state = SessionState(productor: _productor());

      expect(state.autenticado, isTrue);
      expect(state.totalAcreditado, 1250.75);
      expect(state.totalPagado, 1000);
      expect(state.saldo, 250.75);
    });

    test('sin productor no está autenticado y los totales son cero', () {
      const state = SessionState();

      expect(state.autenticado, isFalse);
      expect(state.totalAcreditado, 0);
      expect(state.totalPagado, 0);
      expect(state.saldo, 0);
    });

    test('busca lotes por id', () {
      final state = SessionState(lotes: [_lote('lote1', '2026-12-01')]);

      expect(state.lotePorId('lote1')?.id, 'lote1');
      expect(state.lotePorId('otro'), isNull);
    });

    test('ordena los lotes recientes sin modificar la lista original', () {
      final original = [
        _lote('viejo', '2026-01-01'),
        _lote('nuevo', '2026-12-01'),
      ];
      final state = SessionState(lotes: original);

      expect(state.lotesRecientes.map((l) => l.id), ['nuevo', 'viejo']);
      expect(original.map((l) => l.id), ['viejo', 'nuevo']);
    });

    test('ordena los eventos del lote por fecha ascendente', () {
      final state = SessionState(
        eventos: {
          'lote1': [
            _evento('e2', '2026-12-02 10:00:00.000Z'),
            _evento('e1', '2026-12-01 10:00:00.000Z'),
          ],
        },
      );

      expect(state.eventosDelLote('lote1').map((e) => e.id), ['e1', 'e2']);
      expect(state.eventosDelLote('desconocido'), isEmpty);
    });

    test('copyWith conserva los campos no indicados', () {
      final state = SessionState(
        productor: _productor(),
        lotes: [_lote('lote1', '2026-12-01')],
        conexion: EstadoConexion.sinConexion,
        mensaje: 'Sin conexión',
      );

      final copia = state.copyWith(
        conexion: EstadoConexion.enLinea,
        mensaje: null,
      );

      expect(copia.productor, same(state.productor));
      expect(copia.lotes, same(state.lotes));
      expect(copia.conexion, EstadoConexion.enLinea);
      expect(copia.mensaje, isNull);
      expect(copia.cargando, state.cargando);
    });
  });
}
