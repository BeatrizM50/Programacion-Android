import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:agroacopio_mobile/core/formato.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
  });

  group('aFecha', () {
    test('convierte una fecha UTC de PocketBase a hora local', () {
      final fecha = aFecha('2026-12-01 00:00:00.000Z');

      expect(fecha, isNotNull);
      expect(fecha!.isUtc, isFalse);
      expect(fecha.toUtc(), DateTime.utc(2026, 12, 1));
    });

    test('asume UTC cuando el texto no trae zona horaria', () {
      final fecha = aFecha('2026-12-01 10:30:00.000');

      expect(fecha?.toUtc(), DateTime.utc(2026, 12, 1, 10, 30));
    });

    test('devuelve null para valores vacíos o inválidos', () {
      expect(aFecha(null), isNull);
      expect(aFecha(''), isNull);
      expect(aFecha('   '), isNull);
      expect(aFecha('no es una fecha'), isNull);
    });
  });

  group('formatos de presentación', () {
    test('fechaCorta usa dd/MM/yyyy', () {
      expect(fechaCorta('2026-03-09 12:00:00.000Z'), '09/03/2026');
    });

    test('fechaISO rellena mes y día con ceros', () {
      expect(fechaISO(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('aFechaPocketBase fija el mediodía UTC', () {
      expect(
        aFechaPocketBase(DateTime(2026, 1, 5)),
        '2026-01-05 12:00:00.000Z',
      );
    });

    test('porcentajeFactor redondea el factor a porcentaje', () {
      expect(porcentajeFactor(1), '100 %');
      expect(porcentajeFactor(0.7), '70 %');
      expect(porcentajeFactor(0.405), '41 %');
    });

    test('dinero y kilos respetan el formato local español', () {
      expect(dinero(null), '\$ 0,00');
      expect(dinero(1234.5), '\$ 1.234,50');
      expect(kilos(null), '—');
      expect(kilos(1500), '1.500 kg');
    });

    test('numero devuelve guion cuando no hay valor', () {
      expect(numero(null), '—');
      expect(numero(2500), '2.500');
    });
  });
}
