import 'package:flutter_test/flutter_test.dart';

import 'package:agroacopio_mobile/data/models.dart';

void main() {
  group('Productor', () {
    test('lee totales calculados por el backend', () {
      final productor = Productor.fromJson({
        'id': 'p1',
        'codigo': 'P-001',
        'nombre': 'Ana Pérez',
        'telefono': '555-0100',
        'ubicacion': 'San José',
        'total_acreditado': '1250.75',
        'total_pagado': 1000,
        'saldo': '250.75',
      });

      expect(productor.codigo, 'P-001');
      expect(productor.totalAcreditado, 1250.75);
      expect(productor.totalPagado, 1000);
      expect(productor.saldo, 250.75);
      expect(productor.tieneSaldoPendiente, isTrue);
    });

    test('no marca saldo pendiente para diferencias insignificantes', () {
      final productor = Productor.fromJson({'saldo': 0.001});
      expect(productor.tieneSaldoPendiente, isFalse);
    });
  });

  group('Configuracion', () {
    test('usa los factores por defecto cuando faltan datos', () {
      final configuracion = Configuracion.fromJson({});

      expect(configuracion.factor('A'), 1);
      expect(configuracion.factor('B'), 0.7);
      expect(configuracion.factor('C'), 0.4);
      expect(configuracion.factor('D'), 0);
    });

    test('lee los factores enviados por el servidor', () {
      final configuracion = Configuracion.fromJson({
        'factores_calidad': {'A': '0.95', 'B': 0.6, 'C': 0.3},
        'dias_por_vencer': 7,
        'hoy': '2026-11-30',
      });

      expect(configuracion.factor('A'), 0.95);
      expect(configuracion.factor('B'), 0.6);
      expect(configuracion.diasPorVencer, 7);
      expect(configuracion.hoy, '2026-11-30');
    });
  });

  group('Lote', () {
    Lote crearLote([Map<String, dynamic> extra = const {}]) {
      return Lote.fromJson({
        'id': 'lote1',
        'codigo': 'L-0001',
        'productor': 'p1',
        'producto': 'prod1',
        'estado': 'anunciado',
        'cantidad_estimada': '120.5',
        'fecha_prevista': '2026-12-05 12:00:00.000Z',
        'fotos': ['foto 1.jpg'],
        'expand': {
          'producto': {'nombre': 'Maíz'},
        },
        ...extra,
      });
    }

    test('mapea los campos del anuncio y del producto expandido', () {
      final lote = crearLote();

      expect(lote.id, 'lote1');
      expect(lote.codigo, 'L-0001');
      expect(lote.productoNombre, 'Maíz');
      expect(lote.cantidadEstimada, 120.5);
      expect(lote.fotos, ['foto 1.jpg']);
      expect(lote.puedeCancelar, isTrue);
      expect(lote.fuePesado, isFalse);
    });

    test('lee los cálculos que agrega el backend', () {
      final lote = crearLote({
        'estado': 'aceptado',
        'peso_neto': 100,
        'factor_calidad': 0.7,
        'valor': '350.25',
        'vencido': 'true',
        'por_vencer': 1,
      });

      expect(lote.pesoNeto, 100);
      expect(lote.factorCalidad, 0.7);
      expect(lote.valor, 350.25);
      expect(lote.vencido, isTrue);
      expect(lote.porVencer, isTrue);
      expect(lote.estaAceptado, isTrue);
      expect(lote.puedeCancelar, isFalse);
      expect(lote.fuePesado, isTrue);
    });

    test('construye la URL de la foto codificando el nombre', () {
      final lote = crearLote();

      expect(
        lote.urlFoto('http://10.0.2.2:8090/', 'foto 1.jpg', thumb: '200x200'),
        'http://10.0.2.2:8090/api/files/lotes/lote1/foto%201.jpg?thumb=200x200',
      );
    });
  });

  group('Evento y Pago', () {
    test('Evento lee la transición de estado', () {
      final evento = Evento.fromJson({
        'id': 'e1',
        'lote': 'lote1',
        'estado_anterior': 'recibido',
        'estado_nuevo': 'en_control',
        'fecha': '2026-12-01 09:00:00.000Z',
        'detalle': 'Pesaje registrado',
      });

      expect(evento.estadoAnterior, 'recibido');
      expect(evento.estadoNuevo, 'en_control');
      expect(evento.detalle, 'Pesaje registrado');
    });

    test('Pago convierte el importe a número', () {
      final pago = Pago.fromJson({
        'id': 'pg1',
        'importe': '875.50',
        'fecha': '2026-12-02 12:00:00.000Z',
        'concepto': 'Liquidación',
        'referencia': 'TRF-001',
      });

      expect(pago.importe, 875.5);
      expect(pago.concepto, 'Liquidación');
      expect(pago.referencia, 'TRF-001');
    });
  });
}
