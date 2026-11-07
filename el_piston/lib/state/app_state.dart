import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../db/database.dart';
import '../models.dart';
import '../utils/format.dart';

class AppException implements Exception {
  AppException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AppState extends ChangeNotifier {
  AppState({required this.db, DateTime? now}) : now = now ?? DateTime.now();

  final AppDatabase db;
  final DateTime now;

  List<Client> clients = [];
  List<Vehicle> vehicles = [];
  List<Mechanic> mechanics = [];
  List<Part> parts = [];
  List<ServiceOrder> orders = [];
  List<OrderItem> items = [];
  List<Payment> payments = [];

  bool ready = false;

  Future<void> load() async {
    clients = await (db.select(db.clients)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    vehicles = await (db.select(db.vehicles)
          ..orderBy([(t) => OrderingTerm.asc(t.placa)]))
        .get();
    mechanics = await (db.select(db.mechanics)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    parts = await (db.select(db.parts)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    orders = await (db.select(db.orders)
          ..orderBy([(t) => OrderingTerm.desc(t.fechaIngreso)]))
        .get();
    items = await (db.select(db.orderItems)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    payments = await (db.select(db.payments)
          ..orderBy([(t) => OrderingTerm.desc(t.fecha)]))
        .get();
    ready = true;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Búsquedas
  // ---------------------------------------------------------------------------

  Client? client(int? id) {
    if (id == null) return null;
    for (final c in clients) {
      if (c.id == id) return c;
    }
    return null;
  }

  Vehicle? vehicle(int? id) {
    if (id == null) return null;
    for (final v in vehicles) {
      if (v.id == id) return v;
    }
    return null;
  }

  Mechanic? mechanic(int? id) {
    if (id == null) return null;
    for (final m in mechanics) {
      if (m.id == id) return m;
    }
    return null;
  }

  Part? part(int? id) {
    if (id == null) return null;
    for (final p in parts) {
      if (p.id == id) return p;
    }
    return null;
  }

  OrderItem? item(int id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  List<Vehicle> vehiclesOfClient(int clientId) =>
      vehicles.where((v) => v.clienteId == clientId).toList();

  List<ServiceOrder> ordersOfClient(int clientId) =>
      _sortedOrders(orders.where((o) => o.clienteId == clientId));

  List<ServiceOrder> ordersOfVehicle(int vehicleId) =>
      _sortedOrders(orders.where((o) => o.vehiculoId == vehicleId));

  List<ServiceOrder> ordersOfMechanic(int mechanicId) =>
      _sortedOrders(orders.where((o) => o.mecanicoId == mechanicId));

  List<ServiceOrder> openOrdersOfMechanic(int mechanicId) => _sortedOrders(
        orders.where((o) => o.mecanicoId == mechanicId && o.estado.isOpen),
      );

  List<OrderItem> itemsOfOrder(int orderId) {
    final list = items.where((i) => i.ordenId == orderId).toList();
    final labor = list.where((i) => i.esManoObra).toList();
    final rest = list.where((i) => !i.esManoObra).toList();
    return [...labor, ...rest];
  }

  List<Payment> paymentsOfOrder(int orderId) {
    final list = payments.where((p) => p.ordenId == orderId).toList();
    list.sort((a, b) => b.fecha.compareTo(a.fecha));
    return list;
  }

  List<ServiceOrder> _sortedOrders(Iterable<ServiceOrder> source) {
    final list = source.toList();
    list.sort((a, b) => b.fechaIngreso.compareTo(a.fechaIngreso));
    return list;
  }

  List<ServiceOrder> get sortedOrders => _sortedOrders(orders);

  List<ServiceOrder> get activeOrders =>
      _sortedOrders(orders.where((o) => o.estado.isOpen));

  List<ServiceOrder> get recentOrders => sortedOrders.take(6).toList();

  // ---------------------------------------------------------------------------
  // Totales
  // ---------------------------------------------------------------------------

  int totalOf(ServiceOrder order) => items
      .where((i) => i.ordenId == order.id)
      .fold(0, (sum, i) => sum + i.subtotal);

  int laborOf(ServiceOrder order) => items
      .where((i) => i.ordenId == order.id && i.esManoObra)
      .fold(0, (sum, i) => sum + i.subtotal);

  int partsOf(ServiceOrder order) => items
      .where((i) => i.ordenId == order.id && !i.esManoObra)
      .fold(0, (sum, i) => sum + i.subtotal);

  int paidOf(ServiceOrder order) => payments
      .where((p) => p.ordenId == order.id)
      .fold(0, (sum, p) => sum + p.monto);

  int balanceOf(ServiceOrder order) {
    final value = totalOf(order) - paidOf(order);
    return value < 0 ? 0 : value;
  }

  bool hasBalance(ServiceOrder order) => balanceOf(order) > 0;

  int totalBilledOfClient(int clientId) => ordersOfClient(clientId)
      .where((o) => o.estado != OrderStatus.cancelada)
      .fold(0, (sum, o) => sum + totalOf(o));

  int balanceOfClient(int clientId) => ordersOfClient(clientId)
      .where((o) => o.estado != OrderStatus.cancelada)
      .fold(0, (sum, o) => sum + balanceOf(o));

  int totalBilledOfVehicle(int vehicleId) => ordersOfVehicle(vehicleId)
      .where((o) => o.estado != OrderStatus.cancelada)
      .fold(0, (sum, o) => sum + totalOf(o));

  int balanceOfVehicle(int vehicleId) => ordersOfVehicle(vehicleId)
      .where((o) => o.estado != OrderStatus.cancelada)
      .fold(0, (sum, o) => sum + balanceOf(o));

  int openCountOfClient(int clientId) =>
      ordersOfClient(clientId).where((o) => o.estado.isOpen).length;

  int openCountOfVehicle(int vehicleId) =>
      ordersOfVehicle(vehicleId).where((o) => o.estado.isOpen).length;

  int get totalBalance => orders
      .where((o) => o.estado != OrderStatus.cancelada)
      .fold(0, (sum, o) => sum + balanceOf(o));

  List<Client> get clientsWithBalance => clients
      .where((c) => balanceOfClient(c.id) > 0)
      .toList()
    ..sort((a, b) => balanceOfClient(b.id).compareTo(balanceOfClient(a.id)));

  int get lowStockCount => parts.where((p) => p.stock > 0 && p.bajoStock).length;
  int get outOfStockCount => parts.where((p) => p.agotado).length;
  List<Part> get lowStockParts =>
      parts.where((p) => p.bajoStock).toList()
        ..sort((a, b) => a.stock.compareTo(b.stock));
  int get inventoryValue =>
      parts.fold(0, (sum, p) => sum + p.precio * p.stock);

  int get deliveredThisMonth => orders
      .where((o) =>
          o.estado == OrderStatus.entregada &&
          o.fechaEntrega != null &&
          _sameMonth(o.fechaEntrega!, now))
      .length;

  int statusCount(OrderStatus status) =>
      orders.where((o) => o.estado == status).length;

  int get openOrdersCount => orders.where((o) => o.estado.isOpen).length;

  int get repairsCount => statusCount(OrderStatus.reparacion);
  int get readyCount => statusCount(OrderStatus.lista);
  int get diagnosticCount => statusCount(OrderStatus.diagnostico);
  int get receivedCount => statusCount(OrderStatus.recibida);

  DateTime get monthStart => DateTime(now.year, now.month);
  DateTime get monthEnd => DateTime(now.year, now.month + 1, 0, 23, 59, 59);
  DateTime get prevMonthStart => DateTime(now.year, now.month - 1);
  DateTime get prevMonthEnd => DateTime(now.year, now.month, 0, 23, 59, 59);

  int billedBetween(DateTime start, DateTime end) => orders
      .where((o) =>
          o.estado != OrderStatus.cancelada &&
          !o.fechaIngreso.isBefore(start) &&
          !o.fechaIngreso.isAfter(end))
      .fold(0, (sum, o) => sum + totalOf(o));

  int get monthBilling => billedBetween(monthStart, monthEnd);
  int get prevMonthBilling => billedBetween(prevMonthStart, prevMonthEnd);
  int get billingDeltaPercent {
    if (prevMonthBilling == 0) return 0;
    return ((monthBilling - prevMonthBilling) * 100 / prevMonthBilling).round();
  }

  List<Payment> paymentsBetween(DateTime start, DateTime end) => payments
      .where((p) => !p.fecha.isBefore(start) && !p.fecha.isAfter(end))
      .toList()
    ..sort((a, b) => a.fecha.compareTo(b.fecha));

  List<Payment> get monthPayments => paymentsBetween(monthStart, monthEnd);

  int get monthCash => monthPayments
      .where((p) => p.metodo == PaymentMethod.efectivo)
      .fold(0, (sum, p) => sum + p.monto);

  int get monthCard => monthPayments
      .where((p) => p.metodo == PaymentMethod.tarjeta)
      .fold(0, (sum, p) => sum + p.monto);

  int get monthTransfer => monthPayments
      .where((p) => p.metodo == PaymentMethod.transferencia)
      .fold(0, (sum, p) => sum + p.monto);

  int get monthPaymentsTotal =>
      monthPayments.fold(0, (sum, p) => sum + p.monto);

  int get monthAverageTicket {
    final count = monthPayments.map((p) => p.ordenId).toSet().length;
    if (count == 0) return 0;
    return (monthPaymentsTotal / count).round();
  }

  int get monthPaidOrders =>
      monthPayments.map((p) => p.ordenId).toSet().length;

  List<MapEntry<Mechanic, int>> get monthRevenueByMechanic {
    final totals = <int, int>{};
    for (final p in monthPayments) {
      int? mechId;
      for (final o in orders) {
        if (o.id == p.ordenId) {
          mechId = o.mecanicoId;
          break;
        }
      }
      if (mechId != null) totals[mechId] = (totals[mechId] ?? 0) + p.monto;
    }
    final list = mechanics
        .where((m) => totals.containsKey(m.id))
        .map((m) => MapEntry(m, totals[m.id]!))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  List<MapEntry<DateTime, int>> get last7Days {
    final list = <MapEntry<DateTime, int>>[];
    for (var i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final total = payments
          .where((p) =>
              p.fecha.year == day.year &&
              p.fecha.month == day.month &&
              p.fecha.day == day.day)
          .fold(0, (sum, p) => sum + p.monto);
      list.add(MapEntry(day, total));
    }
    return list;
  }

  int get last7DaysTotal => last7Days.fold(0, (sum, e) => sum + e.value);

  List<int> get monthlyWeeks {
    final values = List<int>.filled(5, 0);
    for (final p in monthPayments) {
      final index = ((p.fecha.day - 1) ~/ 7).clamp(0, 4);
      values[index] += p.monto;
    }
    return values;
  }

  int laborOfMechanic(int mechanicId) => orders
      .where((o) => o.mecanicoId == mechanicId)
      .fold(0, (sum, o) => sum + laborOf(o));

  int deliveredOfMechanic(int mechanicId) => orders
      .where((o) =>
          o.mecanicoId == mechanicId &&
          o.estado == OrderStatus.entregada &&
          o.fechaEntrega != null &&
          _sameMonth(o.fechaEntrega!, now))
      .length;

  int repairsOfMechanic(int mechanicId) => orders
      .where((o) => o.mecanicoId == mechanicId && o.estado == OrderStatus.reparacion)
      .length;

  int openOfMechanic(int mechanicId) => orders
      .where((o) => o.mecanicoId == mechanicId && o.estado.isOpen)
      .length;

  int get maxTeamLoad => 2;

  List<MapEntry<Part, int>> get mostUsedPartsThisMonth {
    final monthOrderIds = orders
        .where((o) =>
            o.estado != OrderStatus.cancelada &&
            !o.fechaIngreso.isBefore(monthStart) &&
            !o.fechaIngreso.isAfter(monthEnd))
        .map((o) => o.id)
        .toSet();
    final counts = <int, int>{};
    for (final i in items) {
      if (i.repuestoId != null && monthOrderIds.contains(i.ordenId)) {
        counts[i.repuestoId!] = (counts[i.repuestoId!] ?? 0) + i.cantidad;
      }
    }
    final list = parts
        .where((p) => counts.containsKey(p.id))
        .map((p) => MapEntry(p, counts[p.id]!))
        .toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        if (byCount != 0) return byCount;
        return b.key.precio.compareTo(a.key.precio);
      });
    return list.take(4).toList();
  }

  List<ServiceOrder> get delayedOrders => activeOrders
      .where((o) => o.fechaEstimada != null && o.fechaEstimada!.isBefore(now))
      .toList();

  String nextFolio() {
    var max = 0;
    final re = RegExp(r'(\d+)$');
    for (final o in orders) {
      final match = re.firstMatch(o.folio);
      final n = int.tryParse(match?.group(1) ?? '') ?? 0;
      if (n > max) max = n;
    }
    return 'ORD-${now.year}-${(max + 1).toString().padLeft(3, '0')}';
  }

  // ---------------------------------------------------------------------------
  // Mutaciones
  // ---------------------------------------------------------------------------

  Future<Client> createClient({
    required String nombre,
    required String telefono,
    String? email,
    String? direccion,
    String? nota,
  }) async {
    final id = await db.into(db.clients).insert(ClientsCompanion.insert(
          nombre: nombre.trim(),
          telefono: telefono.trim(),
          email: Value(_blankToNull(email)),
          direccion: Value(_blankToNull(direccion)),
          nota: Value(_blankToNull(nota)),
          creadoEn: now,
        ));
    await load();
    return client(id)!;
  }

  Future<void> updateClient(Client client) async {
    await (db.update(db.clients)..where((t) => t.id.equals(client.id)))
        .write(ClientsCompanion(
      nombre: Value(client.nombre.trim()),
      telefono: Value(client.telefono.trim()),
      email: Value(_blankToNull(client.email)),
      direccion: Value(_blankToNull(client.direccion)),
      nota: Value(_blankToNull(client.nota)),
    ));
    await load();
  }

  Future<void> deleteClient(Client client) async {
    if (vehiclesOfClient(client.id).isNotEmpty) {
      throw AppException('No puedes eliminar un cliente con vehículos registrados.');
    }
    if (ordersOfClient(client.id).isNotEmpty) {
      throw AppException('No puedes eliminar un cliente con órdenes registradas.');
    }
    await (db.delete(db.clients)..where((t) => t.id.equals(client.id))).go();
    await load();
  }

  Future<Vehicle> createVehicle({
    required String placa,
    required String marca,
    required String modelo,
    required int anio,
    required int km,
    required int clienteId,
    String? nota,
  }) async {
    final id = await db.into(db.vehicles).insert(VehiclesCompanion.insert(
          placa: placa.trim().toUpperCase(),
          marca: marca.trim(),
          modelo: modelo.trim(),
          anio: anio,
          km: Value(km),
          clienteId: clienteId,
          nota: Value(_blankToNull(nota)),
        ));
    await load();
    return vehicle(id)!;
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    await (db.update(db.vehicles)..where((t) => t.id.equals(vehicle.id)))
        .write(VehiclesCompanion(
      placa: Value(vehicle.placa.trim().toUpperCase()),
      marca: Value(vehicle.marca.trim()),
      modelo: Value(vehicle.modelo.trim()),
      anio: Value(vehicle.anio),
      km: Value(vehicle.km),
      clienteId: Value(vehicle.clienteId),
      nota: Value(_blankToNull(vehicle.nota)),
    ));
    await load();
  }

  Future<void> deleteVehicle(Vehicle vehicle) async {
    if (ordersOfVehicle(vehicle.id).isNotEmpty) {
      throw AppException('No puedes eliminar un vehículo con órdenes registradas.');
    }
    await (db.delete(db.vehicles)..where((t) => t.id.equals(vehicle.id))).go();
    await load();
  }

  Future<Mechanic> createMechanic({
    required String nombre,
    required String especialidad,
    required String telefono,
    String color = 'red',
    String? nota,
  }) async {
    final id = await db.into(db.mechanics).insert(MechanicsCompanion.insert(
          nombre: nombre.trim(),
          especialidad: especialidad.trim(),
          telefono: telefono.trim(),
          color: Value(color),
          nota: Value(_blankToNull(nota)),
        ));
    await load();
    return mechanic(id)!;
  }

  Future<void> updateMechanic(Mechanic mechanic) async {
    await (db.update(db.mechanics)..where((t) => t.id.equals(mechanic.id)))
        .write(MechanicsCompanion(
      nombre: Value(mechanic.nombre.trim()),
      especialidad: Value(mechanic.especialidad.trim()),
      telefono: Value(mechanic.telefono.trim()),
      color: Value(mechanic.color),
      nota: Value(_blankToNull(mechanic.nota)),
    ));
    await load();
  }

  Future<void> deleteMechanic(Mechanic mechanic) async {
    if (ordersOfMechanic(mechanic.id).isNotEmpty) {
      throw AppException('No puedes eliminar un mecánico con órdenes asignadas.');
    }
    await (db.delete(db.mechanics)..where((t) => t.id.equals(mechanic.id))).go();
    await load();
  }

  Future<Part> createPart({
    required String nombre,
    required String codigo,
    required String categoria,
    required String ubicacion,
    required int stock,
    required int stockMinimo,
    required int precio,
  }) async {
    final id = await db.into(db.parts).insert(PartsCompanion.insert(
          nombre: nombre.trim(),
          codigo: codigo.trim().toUpperCase(),
          categoria: categoria,
          ubicacion: ubicacion.trim(),
          stock: Value(stock),
          stockMinimo: Value(stockMinimo),
          precio: Value(precio),
        ));
    await load();
    return part(id)!;
  }

  Future<void> updatePart(Part part) async {
    await (db.update(db.parts)..where((t) => t.id.equals(part.id)))
        .write(PartsCompanion(
      nombre: Value(part.nombre.trim()),
      codigo: Value(part.codigo.trim().toUpperCase()),
      categoria: Value(part.categoria),
      ubicacion: Value(part.ubicacion.trim()),
      stock: Value(part.stock),
      stockMinimo: Value(part.stockMinimo),
      precio: Value(part.precio),
    ));
    await load();
  }

  Future<void> deletePart(Part part) async {
    final used = items.where((i) => i.repuestoId == part.id).length;
    if (used > 0) {
      throw AppException('No puedes eliminar un repuesto usado en órdenes.');
    }
    await (db.delete(db.parts)..where((t) => t.id.equals(part.id))).go();
    await load();
  }

  Future<ServiceOrder> createOrder({
    required int clienteId,
    required int vehiculoId,
    required int mecanicoId,
    required Priority prioridad,
    required DateTime fechaIngreso,
    DateTime? fechaEstimada,
    required int kmEntrada,
    String? problema,
    String? diagnostico,
    String? nota,
    String? folio,
  }) async {
    final id = await db.into(db.orders).insert(OrdersCompanion.insert(
          folio: (folio == null || folio.trim().isEmpty)
              ? nextFolio()
              : folio.trim(),
          clienteId: clienteId,
          vehiculoId: vehiculoId,
          mecanicoId: Value(mecanicoId),
          estado: OrderStatus.recibida,
          prioridad: prioridad,
          problema: Value(_blankToNull(problema)),
          diagnostico: Value(_blankToNull(diagnostico)),
          nota: Value(_blankToNull(nota)),
          fechaIngreso: fechaIngreso,
          fechaEstimada: Value(fechaEstimada),
          kmEntrada: Value(kmEntrada),
        ));
    await load();
    return orders.firstWhere((o) => o.id == id);
  }

  Future<void> updateOrder({
    required ServiceOrder order,
    int? mecanicoId,
    Priority? prioridad,
    DateTime? fechaEstimada,
    String? problema,
    String? diagnostico,
    String? nota,
    int? kmEntrada,
  }) async {
    await (db.update(db.orders)..where((t) => t.id.equals(order.id)))
        .write(OrdersCompanion(
      mecanicoId: Value(mecanicoId ?? order.mecanicoId),
      prioridad: Value(prioridad ?? order.prioridad),
      fechaEstimada: Value(fechaEstimada ?? order.fechaEstimada),
      problema: Value(_blankToNull(problema ?? order.problema)),
      diagnostico: Value(_blankToNull(diagnostico ?? order.diagnostico)),
      nota: Value(_blankToNull(nota ?? order.nota)),
      kmEntrada: Value(kmEntrada ?? order.kmEntrada),
    ));
    await load();
  }

  Future<void> changeOrderStatus(ServiceOrder order, OrderStatus status) async {
    await (db.update(db.orders)..where((t) => t.id.equals(order.id)))
        .write(OrdersCompanion(
      estado: Value(status),
      fechaEntrega: Value(status == OrderStatus.entregada ? now : null),
    ));
    await load();
  }

  OrderStatus nextStatus(ServiceOrder order) {
    switch (order.estado) {
      case OrderStatus.recibida:
        return OrderStatus.diagnostico;
      case OrderStatus.diagnostico:
        return OrderStatus.reparacion;
      case OrderStatus.reparacion:
        return OrderStatus.lista;
      case OrderStatus.lista:
        return OrderStatus.entregada;
      case OrderStatus.entregada:
        return OrderStatus.reparacion;
      case OrderStatus.cancelada:
        return OrderStatus.recibida;
    }
  }

  Future<void> deleteOrder(ServiceOrder order) async {
    await db.transaction(() async {
      final list = await (db.select(db.orderItems)
            ..where((t) => t.ordenId.equals(order.id) & t.repuestoId.isNotNull()))
          .get();
      for (final row in list) {
        await db.customUpdate(
          'UPDATE parts SET stock = stock + ? WHERE id = ?',
          variables: [
            Variable.withInt(row.cantidad),
            Variable.withInt(row.repuestoId!),
          ],
        );
      }
      await (db.delete(db.orderItems)..where((t) => t.ordenId.equals(order.id)))
          .go();
      await (db.delete(db.payments)..where((t) => t.ordenId.equals(order.id)))
          .go();
      await (db.delete(db.orders)..where((t) => t.id.equals(order.id))).go();
    });
    await load();
  }

  Future<void> addLabor({
    required ServiceOrder order,
    required String descripcion,
    required int cantidad,
    required int precioUnitario,
  }) async {
    await db.into(db.orderItems).insert(OrderItemsCompanion.insert(
          ordenId: order.id,
          tipo: kItemLabor,
          descripcion: descripcion.trim(),
          cantidad: Value(cantidad),
          precioUnitario: Value(precioUnitario),
        ));
    await load();
  }

  Future<void> addPartToOrder({
    required ServiceOrder order,
    required Part part,
    required int cantidad,
  }) async {
    if (cantidad <= 0) throw AppException('La cantidad debe ser mayor a cero.');
    if (part.stock < cantidad) {
      throw AppException('Stock insuficiente: solo hay ${part.stock} unidades.');
    }
    await db.transaction(() async {
      final current = await (db.select(db.parts)
            ..where((t) => t.id.equals(part.id)))
          .getSingle();
      if (current.stock < cantidad) {
        throw AppException('Stock insuficiente: solo hay ${current.stock} unidades.');
      }
      await db.into(db.orderItems).insert(OrderItemsCompanion.insert(
            ordenId: order.id,
            tipo: kItemPart,
            descripcion: part.nombre,
            cantidad: Value(cantidad),
            precioUnitario: Value(part.precio),
            repuestoId: Value(part.id),
          ));
      await db.customUpdate(
        'UPDATE parts SET stock = stock - ? WHERE id = ?',
        variables: [Variable.withInt(cantidad), Variable.withInt(part.id)],
      );
    });
    await load();
  }

  Future<void> deleteItem(OrderItem orderItem) async {
    await db.transaction(() async {
      if (orderItem.repuestoId != null) {
        await db.customUpdate(
          'UPDATE parts SET stock = stock + ? WHERE id = ?',
          variables: [
            Variable.withInt(orderItem.cantidad),
            Variable.withInt(orderItem.repuestoId!),
          ],
        );
      }
      await (db.delete(db.orderItems)..where((t) => t.id.equals(orderItem.id)))
          .go();
    });
    await load();
  }

  Future<void> addPayment({
    required ServiceOrder order,
    required int monto,
    required PaymentMethod metodo,
    required DateTime fecha,
    String? nota,
  }) async {
    if (monto <= 0) throw AppException('El monto debe ser mayor a cero.');
    final balance = balanceOf(order);
    if (balance > 0 && monto > balance) {
      throw AppException('El monto no puede superar el saldo de ${money(balance)}.');
    }
    await db.into(db.payments).insert(PaymentsCompanion.insert(
          ordenId: order.id,
          monto: monto,
          metodo: metodo,
          fecha: fecha,
          nota: Value(_blankToNull(nota)),
        ));
    await load();
  }

  Future<void> deletePayment(Payment payment) async {
    await (db.delete(db.payments)..where((t) => t.id.equals(payment.id))).go();
    await load();
  }

  Future<void> updateOrderNotes({
    required ServiceOrder order,
    String? problema,
    String? diagnostico,
    String? nota,
  }) async {
    await (db.update(db.orders)..where((t) => t.id.equals(order.id)))
        .write(OrdersCompanion(
      problema: Value(_blankToNull(problema ?? order.problema)),
      diagnostico: Value(_blankToNull(diagnostico ?? order.diagnostico)),
      nota: Value(_blankToNull(nota ?? order.nota)),
    ));
    await load();
  }

  String? _blankToNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static bool _sameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;
}
