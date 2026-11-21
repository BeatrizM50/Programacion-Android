import 'package:flutter_test/flutter_test.dart';
import 'package:taller/core/formato.dart';
import 'package:taller/data/database/app_database.dart';
import 'package:taller/data/modelos/consultas.dart';
import 'package:taller/domain/estado_orden.dart';
import 'package:taller/domain/tipo_equipo.dart';

void main() {
  group('Flujo de estados de una orden', () {
    test('recibida solo puede pasar a reparación o cancelarse', () {
      expect(
        EstadoOrden.recibida.transicionesPermitidas,
        containsAll([EstadoOrden.enReparacion, EstadoOrden.cancelada]),
      );
      expect(
        EstadoOrden.recibida.transicionesPermitidas,
        isNot(contains(EstadoOrden.entregada)),
      );
    });

    test('una orden lista se entrega y una entregada ya no cambia', () {
      expect(
        EstadoOrden.lista.transicionesPermitidas,
        contains(EstadoOrden.entregada),
      );
      expect(EstadoOrden.entregada.transicionesPermitidas, isEmpty);
      expect(EstadoOrden.cancelada.transicionesPermitidas, isEmpty);
    });

    test('solo los estados recibida, en reparación y lista están abiertos', () {
      expect(EstadoOrden.recibida.estaAbierta, isTrue);
      expect(EstadoOrden.enReparacion.estaAbierta, isTrue);
      expect(EstadoOrden.lista.estaAbierta, isTrue);
      expect(EstadoOrden.entregada.estaAbierta, isFalse);
      expect(EstadoOrden.cancelada.estaAbierta, isFalse);
    });

    test('desdeNombre tolera valores desconocidos', () {
      expect(
        EstadoOrden.desdeNombre('enReparacion'),
        EstadoOrden.enReparacion,
      );
      expect(EstadoOrden.desdeNombre('otro'), EstadoOrden.recibida);
    });
  });

  group('Totales de la orden', () {
    test('el total suma mano de obra y repuestos usados', () {
      final orden = Orden(
        id: 1,
        equipoId: 1,
        tecnicoId: null,
        fallaReportada: 'No enciende',
        diagnostico: null,
        estado: 'enReparacion',
        costoManoObra: 25,
        costoRepuestos: 30,
        fechaRecepcion: DateTime(2026, 11, 19),
        fechaEntrega: null,
        fechaActualizacion: DateTime(2026, 11, 19),
      );
      final equipo = Equipo(
        id: 1,
        tipo: 'celular',
        marca: 'Samsung',
        modelo: 'Galaxy A52',
        numeroSerie: 'SM-A525-001',
        clienteId: 1,
        creadoEn: DateTime(2026, 11, 19),
      );
      final cliente = Cliente(
        id: 1,
        nombre: 'María López',
        telefono: '5551-2345',
        creadoEn: DateTime(2026, 11, 19),
      );

      final resumen = OrdenResumen(
        orden: orden,
        equipo: equipo,
        cliente: cliente,
      );

      expect(resumen.total, 55);
      expect(resumen.descripcionEquipo, 'Samsung Galaxy A52');
      expect(resumen.estado, EstadoOrden.enReparacion);
      expect(resumen.tieneResponsable, isFalse);
    });
  });

  group('Formato', () {
    test('la moneda conserva dos decimales', () {
      expect(formatearMoneda(37.5), contains('37'));
      expect(formatearMoneda(37.5), contains('50'));
    });

    test('la fecha usa día/mes/año', () {
      expect(formatearFecha(DateTime(2026, 11, 9)), '09/11/2026');
    });
  });

  group('Tipos de equipo', () {
    test('se interpretan los nombres guardados en la base de datos', () {
      expect(TipoEquipo.desdeNombre('laptop'), TipoEquipo.laptop);
      expect(TipoEquipo.desdeNombre('desconocido'), TipoEquipo.otro);
    });
  });
}
