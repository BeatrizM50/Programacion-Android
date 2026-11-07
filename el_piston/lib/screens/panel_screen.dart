import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/order_dialogs.dart';
import '../widgets/ui.dart';
import 'order_detail_screen.dart';

class PanelScreen extends StatelessWidget {
  const PanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = state.now;
    return PageScaffold(
      current: 'panel',
      pageName: 'Panel',
      onNewOrder: () async {
        final order = await showNewOrderDialog(context);
        if (order != null && context.mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order.id)),
          );
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PANEL DE CONTROL',
                style: inter(9.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
            const SizedBox(height: 5),
            Text(
              '${greeting(now)}, recepción',
              style: barlow(33, weight: FontWeight.w800, height: 0.98, letterSpacing: -0.3),
            ),
            const SizedBox(height: 7),
            Text(
              '${dateFull(now)} · ${state.orders.length} órdenes registradas en total',
              style: inter(12.5, color: C.muted, height: 1.5),
            ),
            const SizedBox(height: 15),
            RedButton(
              label: 'Nueva orden',
              icon: Icons.add_rounded,
              onTap: () async {
                final order = await showNewOrderDialog(context);
                if (order != null && context.mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => OrderDetailScreen(orderId: order.id)),
                  );
                }
              },
            ),
            const SizedBox(height: 15),
            _OpenOrdersCard(state: state),
            const SizedBox(height: 9),
            KpiCard(
              icon: Icons.request_quote_outlined,
              label: 'Facturado este mes',
              value: money(state.monthBilling),
              sub: 'Mes anterior: ${money(state.prevMonthBilling)}',
              chip: '${state.billingDeltaPercent}%',
              chipColor: state.billingDeltaPercent < 0 ? C.red : C.green,
              chipBg: state.billingDeltaPercent < 0 ? C.redSoft : C.greenSoft,
            ),
            KpiCard(
              icon: Icons.account_balance_wallet_outlined,
              iconColor: C.amberInk,
              iconBg: C.amberSoft,
              label: 'Saldo por cobrar',
              value: money(state.totalBalance),
              sub: '${state.orders.where((o) => state.hasBalance(o)).length} órdenes pendientes de pago',
              chip: '${state.orders.where((o) => state.hasBalance(o)).length} con saldo',
              chipColor: C.amberInk,
              chipBg: C.amberSoft,
            ),
            KpiCard(
              icon: Icons.warning_amber_rounded,
              label: 'Repuestos por agotarse',
              value: '${state.lowStockCount}',
              sub: 'Artículos en o por debajo del mínimo',
              chip: '${state.outOfStockCount} agotados',
            ),
            const SizedBox(height: 5),
            _StatusGrid(state: state),
            _RecentOrdersCard(state: state),
            _MechanicsLoadCard(state: state),
            _CashCard(state: state),
            _LowStockCard(state: state),
          ],
        ),
      ),
    );
  }
}

class _OpenOrdersCard extends StatelessWidget {
  const _OpenOrdersCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2B1B1B)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF161414), Color(0xFF221111)],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x33221111), blurRadius: 18, offset: Offset(0, 10)),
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
                  gradient: RadialGradient(colors: [Color(0x66D8232A), Color(0x00161414)]),
                ),
              ),
            ),
            Positioned.fill(child: CustomPaint(painter: _HeroStripes())),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9),
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE4373C), C.red2],
                          ),
                          border: Border.all(color: const Color(0x66FF7B7E)),
                        ),
                        child: const Icon(Icons.receipt_long_rounded,
                            size: 17, color: Colors.white),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2927),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          children: [
                            const Dot(color: Color(0xFF37D67A), size: 5),
                            const SizedBox(width: 5),
                            Text('${state.activeOrders.length} activas',
                                style: inter(9.5,
                                    weight: FontWeight.w600,
                                    color: Colors.white)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text('Órdenes abiertas',
                      style: inter(11.5, weight: FontWeight.w500, color: Colors.white60)),
                  const SizedBox(height: 3),
                  Text('${state.activeOrders.length}',
                      style: barlow(38,
                          weight: FontWeight.w700, color: Colors.white, height: 0.9)),
                  const SizedBox(height: 5),
                  Text(
                    '${state.repairsCount} en reparación · ${state.readyCount} lista(s) para entregar',
                    style: inter(10.5, color: Colors.white38),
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

class _HeroStripes extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 8;
    for (var x = -size.height; x < size.width; x += 18) {
      canvas.drawLine(
        Offset(x + size.height, size.height),
        Offset(x, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StatusGrid extends StatelessWidget {
  const _StatusGrid({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Recibida', OrderStatus.recibida, C.red),
      ('En diagnóstico', OrderStatus.diagnostico, C.purple),
      ('En reparación', OrderStatus.reparacion, C.amber),
      ('Lista para entregar', OrderStatus.lista, C.green),
      ('Entregada', OrderStatus.entregada, C.grey),
      ('Cancelada', OrderStatus.cancelada, C.muted2),
    ];
    return Column(
      children: [
        for (var row = 0; row < 3; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (var col = 0; col < 2; col++) ...[
                  if (col > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _StatusCell(
                      label: items[row * 2 + col].$1,
                      count: state.statusCount(items[row * 2 + col].$2),
                      color: items[row * 2 + col].$3,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _StatusCell extends StatelessWidget {
  const _StatusCell({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: C.line),
        boxShadow: C.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: Row(
          children: [
            Container(width: 3, color: color),
            const SizedBox(width: 9),
            Expanded(
              child: Text(label,
                  overflow: TextOverflow.ellipsis,
                  style: inter(10.5, weight: FontWeight.w600, color: C.ink2)),
            ),
            Text('$count',
                style: barlow(17, weight: FontWeight.w700, height: 1)),
            const SizedBox(width: 10),
          ],
        ),
      ),
    );
  }
}

class _RecentOrdersCard extends StatelessWidget {
  const _RecentOrdersCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.line),
        boxShadow: C.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MOVIMIENTO DEL TALLER',
                      style: inter(8.5,
                          weight: FontWeight.w700,
                          color: C.red,
                          letterSpacing: 1.4)),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Órdenes recientes',
                            style: barlow(19, weight: FontWeight.w800, height: 1.05)),
                      ),
                      GhostButton(
                        label: 'Ver todas',
                        icon: Icons.arrow_forward_rounded,
                        onTap: () => openSection(context, 'ordenes'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _tableHeader(),
            for (final order in state.recentOrders) _row(order),
          ],
        ),
      ),
    );
  }

  Widget _tableHeader() {
    return Container(
      height: 30,
      decoration: const BoxDecoration(
        color: C.surface3,
        border: Border(
            top: BorderSide(color: C.line), bottom: BorderSide(color: C.line)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          SizedBox(width: 78, child: _th('ORDEN')),
          SizedBox(width: 110, child: _th('VEHÍCULO')),
          SizedBox(width: 82, child: _th('ESTADO')),
          Expanded(child: _th('MEC.')),
        ],
      ),
    );
  }

  Widget _th(String text) => Text(text,
      style: inter(8, weight: FontWeight.w700, color: C.muted, letterSpacing: 0.7));

  Widget _row(ServiceOrder order) {
    final vehicle = state.vehicle(order.vehiculoId);
    final mechanic = state.mechanic(order.mecanicoId);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: C.lineSoft)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.folio,
                    style: inter(9.5, weight: FontWeight.w700, height: 1.1)),
                const SizedBox(height: 3),
                Text(relativeDay(order.fechaIngreso, state.now),
                    style: inter(8.5, color: C.muted)),
              ],
            ),
          ),
          SizedBox(
            width: 110,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vehicle?.placa ?? '—',
                    style: inter(9.5, weight: FontWeight.w700, height: 1.1)),
                const SizedBox(height: 3),
                Text(vehicle?.descripcion ?? '',
                    overflow: TextOverflow.ellipsis,
                    style: inter(8.5, color: C.muted)),
              ],
            ),
          ),
          SizedBox(
            width: 82,
            child: Align(
              alignment: Alignment.centerLeft,
              child: StatusChip(status: order.estado, small: true),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: mechanic == null
                  ? const SizedBox.shrink()
                  : AvatarBox(
                      name: mechanic.nombre,
                      size: 24,
                      radius: 7,
                      color: mechanicColor(mechanic.color),
                      fontSize: 8,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MechanicsLoadCard extends StatelessWidget {
  const _MechanicsLoadCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.line),
        boxShadow: C.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 12, 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('EQUIPO',
                      style: inter(8.5,
                          weight: FontWeight.w700,
                          color: C.red,
                          letterSpacing: 1.4)),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Carga de mecánicos',
                            style: barlow(19, weight: FontWeight.w800, height: 1.05)),
                      ),
                      IconSquareButton(
                        icon: Icons.arrow_forward_rounded,
                        size: 32,
                        border: C.line,
                        color: C.ink2,
                        onTap: () => openSection(context, 'mecanicos'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            for (var i = 0; i < state.mechanics.length; i++)
              _mechanicRow(context, state.mechanics[i], i == state.mechanics.length - 1),
            InkWell(
              onTap: () => openSection(context, 'ordenes'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Ver órdenes en reparación',
                        style: inter(10.5,
                            weight: FontWeight.w600, color: C.redInk)),
                    const SizedBox(width: 3),
                    const Icon(Icons.arrow_forward_rounded, size: 12, color: C.redInk),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mechanicRow(BuildContext context, Mechanic m, bool last) {
    final open = state.openOfMechanic(m.id);
    final load = (open / state.maxTeamLoad).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 9, 14, 8),
      decoration: BoxDecoration(
        border: last ? null : const Border(top: BorderSide(color: C.lineSoft)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              MechanicAvatar(mechanic: m, size: 32),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.nombre,
                        style: inter(12, weight: FontWeight.w700, height: 1.1)),
                    const SizedBox(height: 2),
                    Text(m.especialidad,
                        style: inter(9.5, color: C.muted)),
                  ],
                ),
              ),
              Text('$open',
                  style: barlow(17, weight: FontWeight.w700, height: 1)),
              const SizedBox(width: 4),
              Text(open == 1 ? 'ABIERTA' : 'ABIERTAS',
                  style: inter(7, weight: FontWeight.w700, color: C.red, letterSpacing: 0.4)),
            ],
          ),
          const SizedBox(height: 7),
          ProgressLine(value: load, height: 4, color: C.red),
        ],
      ),
    );
  }
}

class _CashCard extends StatelessWidget {
  const _CashCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final days = state.last7Days;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.line),
        boxShadow: C.cardShadow,
      ),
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
                child: Text('Ingresos de los últimos 7 días',
                    style: barlow(18.5, weight: FontWeight.w800, height: 1.08)),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(money(state.last7DaysTotal),
                      style: barlow(16, weight: FontWeight.w700, height: 1)),
                  const SizedBox(height: 3),
                  Text('TOTAL COBRADO',
                      style: inter(7,
                          weight: FontWeight.w700, color: C.muted, letterSpacing: 0.6)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          MiniBars(
            values: days.map((e) => e.value).toList(),
            labels: days
                .map((e) => capitalize(_weekdayShort(e.key.weekday)))
                .toList(),
            height: 88,
          ),
        ],
      ),
    );
  }

  String _weekdayShort(int weekday) {
    const names = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    return names[weekday - 1];
  }
}

class _LowStockCard extends StatelessWidget {
  const _LowStockCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final parts = state.lowStockParts.take(5).toList();
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.line),
        boxShadow: C.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 12, 8),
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
                        child: Text('Repuestos por agotarse',
                            style: barlow(19, weight: FontWeight.w800, height: 1.05)),
                      ),
                      IconSquareButton(
                        icon: Icons.arrow_forward_rounded,
                        size: 32,
                        color: C.ink2,
                        onTap: () => openSection(context, 'inventario'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            for (final p in parts)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 7, 14, 7),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.nombre,
                              style: inter(11.5, weight: FontWeight.w600, height: 1.1)),
                          const SizedBox(height: 2),
                          Text('${p.codigo} · ${p.ubicacion}',
                              style: inter(8.5, color: C.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Text('${p.stock}',
                                style: barlow(15,
                                    weight: FontWeight.w700, color: C.amberInk)),
                            Text(' / ${p.stockMinimo} mín.',
                                style: inter(8, color: C.muted)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          width: 52,
                          child: ProgressLine(
                            value: (p.stock / (p.stockMinimo == 0 ? 1 : p.stockMinimo))
                                .clamp(0, 1),
                            height: 3,
                            color: C.amber,
                            background: C.amberSoft,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            InkWell(
              onTap: () => openSection(context, 'inventario'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Revisar inventario',
                        style: inter(10.5,
                            weight: FontWeight.w600, color: C.redInk)),
                    const SizedBox(width: 3),
                    const Icon(Icons.arrow_forward_rounded, size: 12, color: C.redInk),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
