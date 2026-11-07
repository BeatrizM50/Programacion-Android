import 'package:flutter/material.dart';

import '../db/database.dart';

export '../db/database.dart'
    show Client, Mechanic, Part, Payment, ServiceOrder, Vehicle, OrderItem;

enum OrderStatus {
  recibida('recibida', 'Recibida'),
  diagnostico('diagnostico', 'En diagnóstico'),
  reparacion('reparacion', 'En reparación'),
  lista('lista', 'Lista para entregar'),
  entregada('entregada', 'Entregada'),
  cancelada('cancelada', 'Cancelada');

  const OrderStatus(this.db, this.label);
  final String db;
  final String label;

  static OrderStatus fromDb(String value) =>
      values.firstWhere((e) => e.db == value, orElse: () => recibida);

  bool get isOpen => this != entregada && this != cancelada;
  bool get isClosed => this == entregada || this == cancelada;
}

enum Priority {
  baja('baja', 'Baja'),
  media('media', 'Media'),
  alta('alta', 'Alta');

  const Priority(this.db, this.label);
  final String db;
  final String label;

  static Priority fromDb(String value) =>
      values.firstWhere((e) => e.db == value, orElse: () => media);
}

enum PaymentMethod {
  efectivo('efectivo', 'Efectivo'),
  tarjeta('tarjeta', 'Tarjeta'),
  transferencia('transferencia', 'Transferencia');

  const PaymentMethod(this.db, this.label);
  final String db;
  final String label;

  static PaymentMethod fromDb(String value) =>
      values.firstWhere((e) => e.db == value, orElse: () => efectivo);
}

const kItemLabor = 'mano_obra';
const kItemPart = 'repuesto';
const kItemDiagnostic = 'diagnostico';

const kPartCategories = [
  'Aceites y lubricantes',
  'Frenos',
  'Filtros',
  'Motor',
  'Suspensión',
  'Eléctrico',
];

extension VehicleExtras on Vehicle {
  String get descripcion =>
      modelo.startsWith('$marca ') ? modelo : '$marca $modelo';
}

extension PartExtras on Part {
  bool get agotado => stock <= 0;
  bool get bajoStock => stock <= stockMinimo;
}

extension OrderItemExtras on OrderItem {
  int get subtotal => cantidad * precioUnitario;
  bool get esManoObra => tipo == kItemLabor;
  bool get esRepuesto => tipo == kItemPart;
  bool get esDiagnostico => tipo == kItemDiagnostic;
}

extension ServiceOrderExtras on ServiceOrder {
  bool get atrasada =>
      !estado.isClosed &&
      fechaEstimada != null &&
      fechaEstimada!.isBefore(DateTime.now());
}

Color statusColor(OrderStatus status) {
  switch (status) {
    case OrderStatus.recibida:
      return const Color(0xFF2F6BFF);
    case OrderStatus.diagnostico:
      return const Color(0xFF7A3FE4);
    case OrderStatus.reparacion:
      return const Color(0xFFDD8A06);
    case OrderStatus.lista:
      return const Color(0xFF0E8A5F);
    case OrderStatus.entregada:
      return const Color(0xFF0E8A5F);
    case OrderStatus.cancelada:
      return const Color(0xFF71717A);
  }
}

Color statusSoftColor(OrderStatus status) {
  switch (status) {
    case OrderStatus.recibida:
      return const Color(0xFFEAF1FF);
    case OrderStatus.diagnostico:
      return const Color(0xFFF2ECFF);
    case OrderStatus.reparacion:
      return const Color(0xFFFDF1DD);
    case OrderStatus.lista:
      return const Color(0xFFE5F5EE);
    case OrderStatus.entregada:
      return const Color(0xFFE5F5EE);
    case OrderStatus.cancelada:
      return const Color(0xFFF1F0ED);
  }
}

Color priorityColor(Priority p) {
  switch (p) {
    case Priority.alta:
      return const Color(0xFFD8232A);
    case Priority.media:
      return const Color(0xFF9A6700);
    case Priority.baja:
      return const Color(0xFF71717A);
  }
}
