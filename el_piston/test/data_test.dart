import 'package:drift/native.dart';
import 'package:el_piston/db/database.dart';
import 'package:el_piston/models.dart';
import 'package:el_piston/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 11, 6, 21, 15);

Future<AppState> _openState() async {
  final db = AppDatabase(NativeDatabase.memory(), _now);
  final state = AppState(db: db, now: _now);
  await state.load();
  return state;
}

void main() {
  late AppState state;

  setUp(() async {
    state = await _openState();
  });

  tearDown(() async {
    await state.db.close();
  });

  group('Datos iniciales', () {
    test('carga el catálogo completo', () {
      expect(state.clients, hasLength(8));
      expect(state.vehicles, hasLength(10));
      expect(state.mechanics, hasLength(3));
      expect(state.parts, hasLength(17));
      expect(state.orders, hasLength(14));
      expect(state.ready, isTrue);
    });

    test('inventario y alertas coinciden con la referencia', () {
      expect(state.inventoryValue, 2722000);
      expect(state.lowStockCount, 6);
      expect(state.outOfStockCount, 0);
      expect(state.parts.map((p) => p.categoria).toSet(), hasLength(6));
    });

    test('KPIs del panel', () {
      expect(state.openOrdersCount, 4);
      expect(state.repairsCount, 1);
      expect(state.readyCount, 1);
      expect(state.statusCount(OrderStatus.entregada), 9);
      expect(state.statusCount(OrderStatus.cancelada), 1);
      expect(state.clientsWithBalance, hasLength(3));
      expect(state.totalBalance, 422000);
      expect(state.clientsWithBalance.map((c) => c.nombre).toSet(), {
        'María Fernández',
        'Óscar Herrera',
        'Roberto Solano',
      });
    });

    test('facturación y cobros del mes', () {
      expect(state.monthBilling, 495000);
      expect(state.prevMonthBilling, 1235000);
      expect(state.billingDeltaPercent, -60);
      expect(state.monthPaymentsTotal, 495000);
      expect(state.monthCash, 239000);
      expect(state.monthCard, 256000);
      expect(state.monthPayments, hasLength(4));
      expect(state.monthPaidOrders, 4);
      expect(state.monthAverageTicket, 123750);
      expect(state.deliveredThisMonth, 2);
    });

    test('orden 001 coincide con el detalle de referencia', () {
      final order = state.orders.firstWhere((o) => o.folio == 'ORD-2026-001');
      expect(state.totalOf(order), 407000);
      expect(state.laborOf(order), 245000);
      expect(state.partsOf(order), 162000);
      expect(state.paidOf(order), 150000);
      expect(state.balanceOf(order), 257000);
      expect(state.mechanic(order.mecanicoId)?.nombre, 'Luis Ramírez');
      expect(state.vehicle(order.vehiculoId)?.placa, 'SJ-4821');
      expect(order.kmEntrada, 86500);
    });

    test('las órdenes entregadas quedan liquidadas', () {
      final order7 = state.orders.firstWhere((o) => o.folio == 'ORD-2026-007');
      expect(state.totalOf(order7), 300000);
      expect(state.paidOf(order7), 300000);
      expect(state.balanceOf(order7), 0);
    });

    test('mano de obra por mecánico', () {
      final luis = state.mechanics.firstWhere((m) => m.nombre == 'Luis Ramírez');
      final marco = state.mechanics.firstWhere((m) => m.nombre == 'Marco Salas');
      final sofia = state.mechanics.firstWhere((m) => m.nombre == 'Sofía Vargas');
      expect(state.laborOfMechanic(luis.id), 280000);
      expect(state.laborOfMechanic(marco.id), 45000);
      expect(state.laborOfMechanic(sofia.id), 0);
    });

    test('vehículos en taller y clientes con flota', () {
      final inShop = state.vehicles
          .where((v) => state.openCountOfVehicle(v.id) > 0)
          .length;
      final withFleet = state.clients
          .where((c) => state.vehiclesOfClient(c.id).length > 1)
          .length;
      expect(inShop, 4);
      expect(withFleet, 2);
      expect(state.vehicles.map((v) => v.marca).toSet(), hasLength(9));
    });
  });

  group('Mutaciones persistentes', () {
    test('registrar pago actualiza saldo y caja', () async {
      final order = state.orders.firstWhere((o) => o.folio == 'ORD-2026-001');
      await state.addPayment(
        order: order,
        monto: 100000,
        metodo: PaymentMethod.tarjeta,
        fecha: _now,
        nota: 'Abono de prueba',
      );
      final updated =
          state.orders.firstWhere((o) => o.folio == 'ORD-2026-001');
      expect(state.balanceOf(updated), 157000);
      expect(state.monthPayments, hasLength(5));
      expect(state.monthCard, 356000);
    });

    test('agregar repuesto descuenta inventario', () async {
      final order = state.orders.firstWhere((o) => o.folio == 'ORD-2026-005');
      final part = state.parts.firstWhere((p) => p.codigo == 'FIL-ACE-01');
      final before = part.stock;
      await state.addPartToOrder(order: order, part: part, cantidad: 2);
      final after = state.parts.firstWhere((p) => p.id == part.id).stock;
      expect(after, before - 2);
    });

    test('cambiar estado a entregada registra fecha', () async {
      final order = state.orders.firstWhere((o) => o.folio == 'ORD-2026-001');
      await state.changeOrderStatus(order, OrderStatus.entregada);
      final updated =
          state.orders.firstWhere((o) => o.folio == 'ORD-2026-001');
      expect(updated.estado, OrderStatus.entregada);
      expect(updated.fechaEntrega, isNotNull);
    });

    test('crear cliente y vehículo', () async {
      final client = await state.createClient(
        nombre: 'Cliente Prueba',
        telefono: '8000-0000',
      );
      expect(state.clients, hasLength(9));
      final vehicle = await state.createVehicle(
        placa: 'TEST-01',
        marca: 'Mazda',
        modelo: 'CX-5',
        anio: 2024,
        km: 1200,
        clienteId: client.id,
      );
      expect(state.vehicles, hasLength(11));
      expect(vehicle.placa, 'TEST-01');
      expect(vehicle.clienteId, client.id);
    });
  });
}
