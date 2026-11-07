import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/dialogs.dart';
import '../widgets/ui.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _Period {
  const _Period({
    required this.label,
    required this.title,
    required this.start,
    required this.end,
    required this.previousLabel,
    required this.previousValue,
  });

  final String label;
  final String title;
  final DateTime start;
  final DateTime end;
  final String previousLabel;
  final int previousValue;
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _selected = 0;

  List<_Period> _periods(AppState state) {
    final now = state.now;
    final monthStart = DateTime(now.year, now.month);
    final monthEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
    final prevStart = DateTime(now.year, now.month - 1);
    final prevEnd = DateTime(now.year, now.month, 0, 23, 59, 59);
    final threeStart = DateTime(now.year, now.month - 2);
    final sixStart = DateTime(now.year, now.month - 5);
    final yearStart = DateTime(now.year);
    final yearEnd = DateTime(now.year, 12, 31, 23, 59, 59);
    final lastYearStart = DateTime(now.year - 1);
    final lastYearEnd = DateTime(now.year - 1, 12, 31, 23, 59, 59);

    return [
      _Period(
        label: 'Este mes',
        title: 'Este mes',
        start: monthStart,
        end: monthEnd,
        previousLabel: 'Periodo anterior',
        previousValue: state.billedBetween(prevStart, prevEnd),
      ),
      _Period(
        label: 'Mes anterior',
        title: monthName(prevStart),
        start: prevStart,
        end: prevEnd,
        previousLabel: 'Mes anterior',
        previousValue: state.billedBetween(
            DateTime(now.year, now.month - 2), DateTime(now.year, now.month - 1, 0, 23, 59, 59)),
      ),
      _Period(
        label: 'Últimos 3 meses',
        title: 'Últimos 3 meses',
        start: threeStart,
        end: monthEnd,
        previousLabel: 'Periodo anterior',
        previousValue: state.billedBetween(
            sixStart,
            DateTime(now.year, now.month - 2, 0, 23, 59, 59)),
      ),
      _Period(
        label: 'Este año',
        title: 'Este año',
        start: yearStart,
        end: yearEnd,
        previousLabel: 'Año anterior',
        previousValue: state.billedBetween(lastYearStart, lastYearEnd),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final periods = _periods(state);
    final period = periods[_selected];
    final payments = state.paymentsBetween(period.start, period.end);
    final paymentsTotal = payments.fold(0, (sum, p) => sum + p.monto);
    final paidOrderIds = payments.map((p) => p.ordenId).toSet();
    final ticket =
        paidOrderIds.isEmpty ? 0 : (paymentsTotal / paidOrderIds.length).round();
    final billed = state.billedBetween(period.start, period.end);
    final delta = period.previousValue == 0
        ? 0
        : ((billed - period.previousValue) * 100 / period.previousValue).round();

    final cash = payments
        .where((p) => p.metodo == PaymentMethod.efectivo)
        .fold(0, (sum, p) => sum + p.monto);
    final card = payments
        .where((p) => p.metodo == PaymentMethod.tarjeta)
        .fold(0, (sum, p) => sum + p.monto);
    final transfer = payments
        .where((p) => p.metodo == PaymentMethod.transferencia)
        .fold(0, (sum, p) => sum + p.monto);

    final weeks = _weeklyTotals(payments, period);
    final mechanicRows = _mechanicRows(state, payments);
    final usedParts = _usedParts(state, period.start, period.end);
    final debtors = state.clientsWithBalance;

    return PageScaffold(
      current: 'reportes',
      pageName: 'Reportes',
      onNewOrder: () => showNewOrderDialog(context),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ANÁLISIS',
                style: inter(9.5,
                    weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
            const SizedBox(height: 5),
            Text('Reportes del taller',
                style: barlow(31, weight: FontWeight.w800, height: 0.98)),
            const SizedBox(height: 7),
            Text('Facturación, cobros pendientes y rendimiento del equipo.',
                style: inter(12.5, color: C.muted, height: 1.45)),
            const SizedBox(height: 15),
            _PeriodTabs(
              periods: periods,
              selected: _selected,
              onChanged: (index) => setState(() => _selected = index),
            ),
            const SizedBox(height: 10),
            Text(
              '${dateMedium(period.start)} – ${dateMedium(period.end)}',
              style: inter(10, weight: FontWeight.w500, color: C.muted),
            ),
            const SizedBox(height: 9),
            _BillingHero(
              period: period,
              billed: billed,
              delta: delta,
            ),
            KpiCard(
              icon: Icons.payments_outlined,
              label: 'Pagos registrados',
              value: '${payments.length}',
              sub:
                  '${paidOrderIds.length} orden(es) con movimiento en el periodo',
              chip: '${payments.length} pagos',
              chipColor: C.ink2,
              chipBg: C.surface3,
            ),
            KpiCard(
              icon: Icons.confirmation_number_outlined,
              label: 'Ticket promedio',
              value: money(ticket),
              sub: 'Por orden con pagos en el periodo',
              chip: 'Promedio',
              chipColor: C.amberInk,
              chipBg: C.amberSoft,
            ),
            KpiCard(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Saldo por cobrar',
              value: money(state.totalBalance),
              sub: 'Deuda histórica de órdenes abiertas y entregadas',
              chip: '${debtors.length} clientes',
              chipColor: C.red,
              chipBg: C.redSoft,
            ),
            const SizedBox(height: 3),
            _WeeklyCard(
              values: weeks,
              total: paymentsTotal,
            ),
            _MechanicsRevenueCard(rows: mechanicRows),
            _StatusCard(state: state),
            _PaymentMethodsCard(
              cash: cash,
              card: card,
              transfer: transfer,
              total: paymentsTotal,
            ),
            _MostUsedCard(parts: usedParts),
            _DebtorsCard(debtors: debtors, state: state),
            _RestockCard(parts: state.lowStockParts.take(6).toList()),
          ],
        ),
      ),
    );
  }

  List<int> _weeklyTotals(List<Payment> payments, _Period period) {
    final values = List<int>.filled(5, 0);
    for (final payment in payments) {
      final index = ((payment.fecha.day - 1) ~/ 7).clamp(0, 4);
      values[index] += payment.monto;
    }
    return values;
  }

  List<_MechanicRevenue> _mechanicRows(AppState state, List<Payment> payments) {
    final totals = <int, int>{};
    final orders = <int, Set<int>>{};
    for (final payment in payments) {
      for (final order in state.orders) {
        if (order.id == payment.ordenId) {
          final mechanicId = order.mecanicoId;
          if (mechanicId == null) break;
          totals[mechanicId] = (totals[mechanicId] ?? 0) + payment.monto;
          (orders[mechanicId] ??= <int>{}).add(order.id);
          break;
        }
      }
    }
    final rows = state.mechanics
        .where((m) => totals.containsKey(m.id))
        .map((m) => _MechanicRevenue(
              mechanic: m,
              total: totals[m.id]!,
              orders: orders[m.id]?.length ?? 0,
            ))
        .toList()
      ..sort((a, b) => b.total.compareTo(a.total));
    return rows;
  }

  List<MapEntry<Part, int>> _usedParts(
      AppState state, DateTime start, DateTime end) {
    final orderIds = state.orders
        .where((o) =>
            o.estado != OrderStatus.cancelada &&
            !o.fechaIngreso.isBefore(start) &&
            !o.fechaIngreso.isAfter(end))
        .map((o) => o.id)
        .toSet();
    final counts = <int, int>{};
    for (final item in state.items) {
      if (item.repuestoId != null && orderIds.contains(item.ordenId)) {
        counts[item.repuestoId!] = (counts[item.repuestoId!] ?? 0) + item.cantidad;
      }
    }
    final list = state.parts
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
}

class _MechanicRevenue {
  const _MechanicRevenue({
    required this.mechanic,
    required this.total,
    required this.orders,
  });

  final Mechanic mechanic;
  final int total;
  final int orders;
}

class _PeriodTabs extends StatelessWidget {
  const _PeriodTabs({
    required this.periods,
    required this.selected,
    required this.onChanged,
  });

  final List<_Period> periods;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < periods.length; i++) ...[
            GestureDetector(
              onTap: () => onChanged(i),
              child: Container(
                height: 31,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected == i ? C.ink : Colors.white,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                      color: selected == i ? C.ink : C.line),
                  boxShadow: selected == i
                      ? const [
                          BoxShadow(
                              color: Color(0x1A000000),
                              blurRadius: 5,
                              offset: Offset(0, 2))
                        ]
                      : null,
                ),
                child: Text(
                  periods[i].label,
                  style: inter(10.5,
                      weight: selected == i ? FontWeight.w600 : FontWeight.w500,
                      color: selected == i ? Colors.white : C.ink2),
                ),
              ),
            ),
            const SizedBox(width: 7),
          ],
        ],
      ),
    );
  }
}

class _BillingHero extends StatelessWidget {
  const _BillingHero({
    required this.period,
    required this.billed,
    required this.delta,
  });

  final _Period period;
  final int billed;
  final int delta;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 132,
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2B1B1B)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF161414), Color(0xFF221111)],
        ),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33221111), blurRadius: 18, offset: Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              right: -40,
              top: -70,
              child: Container(
                width: 190,
                height: 190,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                      colors: [Color(0x66D8232A), Color(0x00161414)]),
                ),
              ),
            ),
            Positioned.fill(child: CustomPaint(painter: _Stripes())),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE4373C), C.red2],
                          ),
                          border: Border.all(color: const Color(0x66FF7B7E)),
                        ),
                        child: const Icon(Icons.trending_up_rounded,
                            size: 16, color: Colors.white),
                      ),
                      const Spacer(),
                      if (delta != 0)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: delta < 0
                                ? const Color(0x33D8232A)
                                : const Color(0x3322C55E),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            '${delta > 0 ? '+' : ''}$delta%',
                            style: inter(9.5,
                                weight: FontWeight.w700,
                                color: delta < 0
                                    ? const Color(0xFFFF8C8F)
                                    : const Color(0xFF6EE7A8)),
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text('Facturado · ${period.title}',
                      style: inter(10.5,
                          weight: FontWeight.w500, color: Colors.white60)),
                  const SizedBox(height: 3),
                  Text(money(billed),
                      style: barlow(34,
                          weight: FontWeight.w700,
                          color: Colors.white,
                          height: 0.95)),
                  const SizedBox(height: 5),
                  Text(
                    '${period.previousLabel}: ${money(period.previousValue)}',
                    style: inter(9.5, color: Colors.white38),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stripes extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 8;
    for (var x = -size.height; x < size.width; x += 18) {
      canvas.drawLine(
          Offset(x + size.height, size.height), Offset(x, 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WeeklyCard extends StatelessWidget {
  const _WeeklyCard({required this.values, required this.total});

  final List<int> values;
  final int total;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.isEmpty ? 1 : math.max(values.reduce(math.max), 1);
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CAJA',
              style: inter(8.5,
                  weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
          const SizedBox(height: 3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text('Facturación por semana',
                    style: barlow(19, weight: FontWeight.w800, height: 1.05)),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(money(total),
                      style: barlow(18, weight: FontWeight.w700, height: 1)),
                  const SizedBox(height: 3),
                  Text('ESTE MES',
                      style: inter(7,
                          weight: FontWeight.w700,
                          color: C.muted,
                          letterSpacing: 0.6)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 104,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < values.length; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: values[i] == 0
                              ? 4
                              : math.max(8, 92 * values[i] / maxValue),
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: values[i] == 0
                                ? const Color(0xFFEAE7E1)
                                : C.red,
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(2)),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: Text('Sem ${i + 1}',
                      textAlign: TextAlign.center,
                      style: inter(8.5, color: C.muted)),
                ),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              const Icon(Icons.south_east_rounded, size: 11, color: C.red),
              const SizedBox(width: 4),
              Text('Total cobrado en el periodo: ${money(total)}',
                  style: inter(9, color: C.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MechanicsRevenueCard extends StatelessWidget {
  const _MechanicsRevenueCard({required this.rows});
  final List<_MechanicRevenue> rows;

  @override
  Widget build(BuildContext context) {
    final maxValue =
        rows.isEmpty ? 1 : math.max(rows.map((r) => r.total).reduce(math.max), 1);
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('EQUIPO',
              style: inter(8.5,
                  weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
          const SizedBox(height: 3),
          Text('Facturación por mecánico',
              style: barlow(19, weight: FontWeight.w800, height: 1.05)),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('Sin pagos registrados en el periodo.',
                  style: inter(10.5, color: C.muted)),
            ),
          for (final row in rows) ...[
            Row(
              children: [
                MechanicAvatar(mechanic: row.mechanic, size: 28),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(row.mechanic.nombre,
                          style: inter(11,
                              weight: FontWeight.w600, height: 1.1)),
                      const SizedBox(height: 2),
                      Text(
                        '${row.orders} orden(es) con pagos',
                        style: inter(8.5, color: C.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(money(row.total),
                    style: barlow(17, weight: FontWeight.w700, height: 1)),
              ],
            ),
            const SizedBox(height: 7),
            ProgressLine(
              value: row.total / maxValue,
              height: 3,
              color: C.red,
              background: const Color(0xFFEDE9E2),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Recibida', OrderStatus.recibida, C.red),
      ('En diagnóstico', OrderStatus.diagnostico, C.purple),
      ('En reparación', OrderStatus.reparacion, C.amber),
      ('Lista para entregar', OrderStatus.lista, C.green),
      ('Entregada', OrderStatus.entregada, const Color(0xFF1F7A4D)),
      ('Cancelada', OrderStatus.cancelada, C.muted2),
    ];
    final values = [for (final item in items) state.statusCount(item.$2)];
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('OPERACIÓN',
              style: inter(8.5,
                  weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text('Órdenes por estado',
                    style: barlow(19, weight: FontWeight.w800, height: 1.05)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: C.surface3,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text('${state.orders.length} total',
                    style: inter(8.5, weight: FontWeight.w600, color: C.ink2)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: SizedBox(
              width: 154,
              height: 154,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(154, 154),
                    painter: _DonutPainter(
                      values: values,
                      colors: [for (final item in items) item.$3],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${state.orders.length}',
                          style: barlow(30,
                              weight: FontWeight.w700, height: 0.95)),
                      Text('ÓRDENES',
                          style: inter(7.5,
                              weight: FontWeight.w700,
                              color: C.muted,
                              letterSpacing: 1)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                        color: items[i].$3, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(items[i].$1,
                        style: inter(9.5, color: C.ink2)),
                  ),
                  Text('${values[i]}',
                      style: inter(9.5, weight: FontWeight.w700)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.values, required this.colors});

  final List<int> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0, (sum, v) => sum + v);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..color = const Color(0xFFF0EDE7);
    canvas.drawCircle(center, radius, base);
    if (total == 0) return;
    var start = -math.pi / 2;
    const gap = 0.035;
    for (var i = 0; i < values.length; i++) {
      if (values[i] == 0) continue;
      final sweep = 2 * math.pi * values[i] / total;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.butt
        ..color = colors[i];
      canvas.drawArc(rect, start + gap / 2, math.max(sweep - gap, 0.01), false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

class _PaymentMethodsCard extends StatelessWidget {
  const _PaymentMethodsCard({
    required this.cash,
    required this.card,
    required this.transfer,
    required this.total,
  });

  final int cash;
  final int card;
  final int transfer;
  final int total;

  @override
  Widget build(BuildContext context) {
    final maxValue = math.max(math.max(cash, card), math.max(transfer, 1));
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('COBROS',
              style: inter(8.5,
                  weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
          const SizedBox(height: 3),
          Text('Métodos de pago',
              style: barlow(19, weight: FontWeight.w800, height: 1.05)),
          const SizedBox(height: 12),
          _method('Efectivo', cash, maxValue),
          const SizedBox(height: 13),
          _method('Tarjeta', card, maxValue),
          if (transfer > 0) ...[
            const SizedBox(height: 13),
            _method('Transferencia', transfer, maxValue),
          ],
        ],
      ),
    );
  }

  Widget _method(String label, int value, int maxValue) {
    final percent = total == 0 ? 0 : (value * 100 / total).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: inter(10, color: C.ink2))),
            Text(money(value),
                style: inter(10.5, weight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 5),
        ProgressLine(
          value: value / maxValue,
          height: 5,
          color: C.ink,
          background: const Color(0xFFEDE9E2),
        ),
        const SizedBox(height: 4),
        Text('$percent% del total', style: inter(8, color: C.muted)),
      ],
    );
  }
}

class _MostUsedCard extends StatelessWidget {
  const _MostUsedCard({required this.parts});
  final List<MapEntry<Part, int>> parts;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('INVENTARIO',
              style: inter(8.5,
                  weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text('Repuestos más usados',
                    style: barlow(19, weight: FontWeight.w800, height: 1.05)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: C.surface3,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text('Este mes',
                    style: inter(8.5, weight: FontWeight.w600, color: C.ink2)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (parts.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('Sin consumos registrados en el periodo.',
                  style: inter(10.5, color: C.muted)),
            ),
          for (var i = 0; i < parts.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: C.redSoft,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('${i + 1}',
                        style: inter(8.5,
                            weight: FontWeight.w700, color: C.red)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(parts[i].key.nombre,
                            overflow: TextOverflow.ellipsis,
                            style: inter(10.5,
                                weight: FontWeight.w600, height: 1.1)),
                        const SizedBox(height: 2),
                        Text(
                          '${parts[i].key.codigo} · ${parts[i].key.categoria}',
                          overflow: TextOverflow.ellipsis,
                          style: inter(8, color: C.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${parts[i].value} uso(s)',
                          style: inter(8,
                              weight: FontWeight.w600, color: C.redInk)),
                      const SizedBox(height: 2),
                      Text(money(parts[i].key.precio),
                          style: inter(10, weight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DebtorsCard extends StatelessWidget {
  const _DebtorsCard({required this.debtors, required this.state});

  final List<Client> debtors;
  final AppState state;

  static const _widths = [150.0, 82.0, 62.0, 90.0];

  @override
  Widget build(BuildContext context) {
    final shown = debtors.take(3).toList();
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CUENTAS POR COBRAR',
              style: inter(8.5,
                  weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text('Clientes con saldo pendiente',
                    style: barlow(19, weight: FontWeight.w800, height: 1.05)),
              ),
              Text(money(state.totalBalance),
                  style: barlow(15, weight: FontWeight.w700, color: C.red)),
            ],
          ),
          const SizedBox(height: 9),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: _widths.reduce((a, b) => a + b),
              child: Column(
                children: [
                  Container(
                    height: 28,
                    decoration: const BoxDecoration(
                      color: C.surface3,
                      border: Border(
                        top: BorderSide(color: C.line),
                        bottom: BorderSide(color: C.line),
                      ),
                    ),
                    child: Row(
                      children: [
                        _header('CLIENTE', _widths[0]),
                        _header('TELÉFONO', _widths[1]),
                        _header('ÓRDENES', _widths[2]),
                        _header('ÚLTIMA COMPRA', _widths[3]),
                      ],
                    ),
                  ),
                  if (shown.isEmpty)
                    SizedBox(
                      width: _widths.reduce((a, b) => a + b),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text('Sin saldos pendientes.',
                            style: inter(10.5, color: C.muted)),
                      ),
                    ),
                  for (final client in shown)
                    Container(
                      height: 48,
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: C.lineSoft)),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: _widths[0],
                            child: Row(
                              children: [
                                AvatarBox(name: client.nombre, size: 26, radius: 7),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(client.nombre,
                                      overflow: TextOverflow.ellipsis,
                                      style: inter(9.5,
                                          weight: FontWeight.w600, height: 1.1)),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: _widths[1],
                            child: Text(client.telefono,
                                style: inter(9, color: C.ink2)),
                          ),
                          SizedBox(
                            width: _widths[2],
                            child: Text(
                              '${state.ordersOfClient(client.id).where((o) => state.hasBalance(o)).length}',
                              style: inter(9.5, weight: FontWeight.w600),
                            ),
                          ),
                          SizedBox(
                            width: _widths[3],
                            child: Text(
                              _lastPaymentLabel(client),
                              style: inter(9.5, weight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _lastPaymentLabel(Client client) {
    final orderIds = state.ordersOfClient(client.id).map((o) => o.id).toSet();
    DateTime? last;
    for (final payment in state.payments) {
      if (orderIds.contains(payment.ordenId) &&
          (last == null || payment.fecha.isAfter(last))) {
        last = payment.fecha;
      }
    }
    return last == null ? '—' : dateMedium(last);
  }

  Widget _header(String text, double width) => SizedBox(
        width: width,
        child: Text(text,
            style: inter(7.5,
                weight: FontWeight.w700,
                color: C.muted,
                letterSpacing: 0.5)),
      );
}

class _RestockCard extends StatelessWidget {
  const _RestockCard({required this.parts});
  final List<Part> parts;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('REPOSICIÓN',
              style: inter(8.5,
                  weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text('Alertas de inventario',
                    style: barlow(19, weight: FontWeight.w800, height: 1.05)),
              ),
              GhostButton(
                label: 'Ver inventario',
                icon: Icons.arrow_forward_rounded,
                onTap: () => openSection(context, 'inventario'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final part in parts)
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 7),
              decoration: BoxDecoration(
                color: C.surface2,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: C.lineSoft),
              ),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: C.amberSoft,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Icon(Icons.inventory_2_outlined,
                        size: 13, color: C.amberInk),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(part.nombre,
                            overflow: TextOverflow.ellipsis,
                            style: inter(10,
                                weight: FontWeight.w600, height: 1.1)),
                        const SizedBox(height: 2),
                        Text(
                          '${part.stock} en stock · ${part.codigo} · ${part.ubicacion}',
                          overflow: TextOverflow.ellipsis,
                          style: inter(7.5, color: C.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: C.amberSoft,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(part.agotado ? 'Agotado' : 'Bajo',
                        style: inter(7.5,
                            weight: FontWeight.w700, color: C.amberInk)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
