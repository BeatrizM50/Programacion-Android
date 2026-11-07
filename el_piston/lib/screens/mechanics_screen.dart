import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/dialog_base.dart';
import '../widgets/dialogs.dart';
import '../widgets/ui.dart';
import 'order_detail_screen.dart';

class MechanicsScreen extends StatelessWidget {
  const MechanicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final activeOrders = state.orders.where((o) => o.estado.isOpen).length;
    final delivered = state.deliveredThisMonth;

    return PageScaffold(
      current: 'mecanicos',
      pageName: 'Mecánicos',
      onNewOrder: () => showNewOrderDialog(context),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('EQUIPO DEL TALLER',
                style: inter(9.5,
                    weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
            const SizedBox(height: 5),
            Text('Mecánicos',
                style: barlow(33, weight: FontWeight.w800, height: 0.98)),
            const SizedBox(height: 7),
            Text('Carga de trabajo, especialidades y órdenes asignadas.',
                style: inter(12.5, color: C.muted, height: 1.45)),
            const SizedBox(height: 15),
            RedButton(
              label: 'Nuevo mecánico',
              icon: Icons.add_rounded,
              onTap: () async {
                await showMechanicDialog(context);
              },
            ),
            const SizedBox(height: 15),
            StatCard(
              label: 'Mecánicos activos',
              value: '${state.mechanics.length}',
              sub: '${state.mechanics.length} en total',
            ),
            StatCard(
              label: 'Órdenes abiertas asignadas',
              value: '$activeOrders',
              sub: 'Repartidas entre el equipo',
            ),
            StatCard(
              label: 'Órdenes entregadas este mes',
              value: '$delivered',
              sub: 'Trabajo cerrado en ${monthName(state.now)}',
            ),
            const SizedBox(height: 4),
            for (final mechanic in state.mechanics)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _MechanicCard(mechanic: mechanic),
              ),
          ],
        ),
      ),
    );
  }
}

class _MechanicCard extends StatelessWidget {
  const _MechanicCard({required this.mechanic});
  final Mechanic mechanic;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final open = state.openOfMechanic(mechanic.id);
    final orders = state.openOrdersOfMechanic(mechanic.id);
    final load = (open / state.maxTeamLoad).clamp(0.0, 1.0);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MechanicAvatar(mechanic: mechanic, size: 50),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(mechanic.nombre,
                              overflow: TextOverflow.ellipsis,
                              style: barlow(22,
                                  weight: FontWeight.w800, height: 1.05)),
                        ),
                        const SizedBox(width: 7),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: C.greenSoft,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text('Activo',
                              style: inter(8.5,
                                  weight: FontWeight.w700, color: C.green)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(mechanic.especialidad,
                        style: inter(10, color: C.muted)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.phone_outlined, size: 11, color: C.red),
                        const SizedBox(width: 4),
                        Text(mechanic.telefono,
                            style: inter(10,
                                weight: FontWeight.w600, color: C.redInk)),
                      ],
                    ),
                  ],
                ),
              ),
              IconSquareButton(
                icon: Icons.edit_outlined,
                size: 30,
                border: Colors.transparent,
                background: Colors.transparent,
                color: C.muted,
                onTap: () async {
                  await showMechanicDialog(context, mechanic: mechanic);
                },
              ),
              IconSquareButton(
                icon: Icons.delete_outline_rounded,
                size: 30,
                border: Colors.transparent,
                background: Colors.transparent,
                color: C.muted,
                onTap: () async {
                  final ok = await showConfirmDialog(
                    context,
                    eyebrow: 'EQUIPO',
                    title: '¿Eliminar a ${mechanic.nombre}?',
                    message:
                        'Solo se puede eliminar un mecánico sin órdenes asignadas.',
                  );
                  if (ok && context.mounted) {
                    try {
                      await AppScope.of(context).deleteMechanic(mechanic);
                    } on AppException catch (e) {
                      if (context.mounted) {
                        showAppSnack(context, e.message, error: true);
                      }
                    }
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: C.surface2,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: C.line),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    _cell('ABIERTAS', '$open'),
                    _dividerVertical(),
                    _cell('EN REPARACIÓN', '${state.repairsOfMechanic(mechanic.id)}'),
                  ],
                ),
                const Divider(height: 1, color: C.line),
                Row(
                  children: [
                    _cell('ENTREGADAS', '${state.deliveredOfMechanic(mechanic.id)}'),
                    _dividerVertical(),
                    _cell(
                      'MANO DE OBRA',
                      money(state.laborOfMechanic(mechanic.id)),
                      large: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text('Carga actual',
                    style: inter(9.5, color: C.muted)),
              ),
              Text('$open / ${state.maxTeamLoad} máximo del equipo',
                  style: inter(9.5, weight: FontWeight.w600, color: C.ink2)),
            ],
          ),
          const SizedBox(height: 6),
          ProgressLine(value: load, height: 5, color: C.red),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text('ÓRDENES ASIGNADAS',
                    style: inter(7.5,
                        weight: FontWeight.w700,
                        color: C.muted,
                        letterSpacing: 0.8)),
              ),
              InkWell(
                onTap: () => openSection(context, 'ordenes'),
                child: Row(
                  children: [
                    Text('Ver todas',
                        style: inter(9.5,
                            weight: FontWeight.w600, color: C.redInk)),
                    const SizedBox(width: 2),
                    const Icon(Icons.chevron_right_rounded,
                        size: 14, color: C.redInk),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (orders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text('Sin órdenes abiertas asignadas.',
                  style: inter(10, color: C.muted)),
            ),
          for (final order in orders)
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => OrderDetailScreen(orderId: order.id)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(order.folio,
                              style: inter(10,
                                  weight: FontWeight.w700, height: 1.1)),
                          const SizedBox(height: 2),
                          Text(
                            '${state.vehicle(order.vehiculoId)?.placa ?? ''} · ${state.client(order.clienteId)?.nombre ?? ''}',
                            overflow: TextOverflow.ellipsis,
                            style: inter(8.5, color: C.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusChip(status: order.estado, small: true),
                  ],
                ),
              ),
            ),
          if (mechanic.nota?.isNotEmpty == true) ...[
            const SizedBox(height: 5),
            const Divider(height: 1, color: C.lineSoft),
            const SizedBox(height: 8),
            Text(mechanic.nota!,
                style: inter(9.5, color: C.muted, height: 1.4)),
          ],
        ],
      ),
    );
  }

  Widget _cell(String label, String value, {bool large = false}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: barlow(large ? 19 : 17,
                    weight: FontWeight.w700, height: 1)),
            const SizedBox(height: 3),
            Text(label,
                style: inter(7.5,
                    weight: FontWeight.w700, color: C.muted, letterSpacing: 0.6)),
          ],
        ),
      ),
    );
  }

  Widget _dividerVertical() => Container(
        width: 1,
        height: 34,
        color: C.line,
      );
}
