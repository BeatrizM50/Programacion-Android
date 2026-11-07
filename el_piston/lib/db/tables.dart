import 'package:drift/drift.dart';

import '../models.dart';

class Clients extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get telefono => text()();
  TextColumn get email => text().nullable()();
  TextColumn get direccion => text().nullable()();
  TextColumn get nota => text().nullable()();
  DateTimeColumn get creadoEn => dateTime()();
}

@TableIndex(name: 'idx_vehicles_client', columns: {#clienteId})
class Vehicles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get placa => text().unique()();
  TextColumn get marca => text()();
  TextColumn get modelo => text()();
  IntColumn get anio => integer()();
  IntColumn get km => integer().withDefault(const Constant(0))();
  IntColumn get clienteId => integer().references(Clients, #id)();
  TextColumn get nota => text().nullable()();
}

class Mechanics extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get especialidad => text()();
  TextColumn get telefono => text()();
  TextColumn get color => text().withDefault(const Constant('red'))();
  TextColumn get nota => text().nullable()();
}

class Parts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text()();
  TextColumn get codigo => text().unique()();
  TextColumn get categoria => text()();
  TextColumn get ubicacion => text()();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  IntColumn get stockMinimo => integer().withDefault(const Constant(0))();
  IntColumn get precio => integer().withDefault(const Constant(0))();
}

@DataClassName('ServiceOrder')
@TableIndex(name: 'idx_orders_fecha', columns: {#fechaIngreso})
class Orders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get folio => text().unique()();
  IntColumn get clienteId => integer().references(Clients, #id)();
  IntColumn get vehiculoId => integer().references(Vehicles, #id)();
  IntColumn get mecanicoId => integer().nullable().references(Mechanics, #id)();
  TextColumn get estado => textEnum<OrderStatus>()();
  TextColumn get prioridad => textEnum<Priority>()();
  TextColumn get problema => text().nullable()();
  TextColumn get diagnostico => text().nullable()();
  TextColumn get nota => text().nullable()();
  DateTimeColumn get fechaIngreso => dateTime()();
  DateTimeColumn get fechaEstimada => dateTime().nullable()();
  DateTimeColumn get fechaEntrega => dateTime().nullable()();
  IntColumn get kmEntrada => integer().withDefault(const Constant(0))();
}

@TableIndex(name: 'idx_items_order', columns: {#ordenId})
class OrderItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ordenId =>
      integer().references(Orders, #id, onDelete: KeyAction.cascade)();
  TextColumn get tipo => text()();
  TextColumn get descripcion => text()();
  IntColumn get cantidad => integer().withDefault(const Constant(1))();
  IntColumn get precioUnitario => integer().withDefault(const Constant(0))();
  IntColumn get repuestoId => integer().nullable().references(Parts, #id)();
}

@TableIndex(name: 'idx_payments_order', columns: {#ordenId})
class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ordenId =>
      integer().references(Orders, #id, onDelete: KeyAction.cascade)();
  IntColumn get monto => integer()();
  TextColumn get metodo => textEnum<PaymentMethod>()();
  DateTimeColumn get fecha => dateTime()();
  TextColumn get nota => text().nullable()();
}
