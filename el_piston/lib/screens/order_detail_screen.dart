import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/dialog_base.dart';
import '../widgets/order_dialogs.dart';
import '../widgets/ui.dart';
import 'client_detail_screen.dart';
import 'vehicle_detail_screen.dart';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final int orderId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    ServiceOrder? order;
    for (final o in state.orders) {
      if (o.id == orderId) {
        order = o;
        break;
      }
    }
    if (order == null) {
      return PageScaffold(
        current: 'ordenes',
        pageName: 'Detalle de orden',
        child: Center(child: Text('Esta orden ya no existe.', style: inter(13, color: C.muted))),
      );
    }
    final client = state.client(order.clienteId);
    final vehicle = state.vehicle(order.vehiculoId);
    final mechanic = state.mechanic(order.mecanicoId);
    final items = state.itemsOfOrder(order.id);
    final laborItems = items.where((i) => i.esManoObra).toList();
    final partItems = items.where((i) => !i.esManoObra).toList();
    final payments = state.paymentsOfOrder(order.id);
    final total = state.totalOf(order);
    final paid = state.paidOf(order);
    final balance = state.balanceOf(order);
    final nextStatus = state.nextStatus(order);
    final progress = total == 0 ? 0.0 : (paid / total).clamp(0.0, 1.0);

    return PageScaffold(
      current: 'ordenes',
      pageName: 'Detalle de orden',
      onNewOrder: () async {
        final created = await showNewOrderDialog(context);
        if (created != null && context.mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: created.id)),
          );
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BackLink(label: 'Órdenes', onTap: () => Navigator.of(context).pop()),
            const SizedBox(height: 10),
            _ActionBar(order: order),
            const SizedBox(height: 14),
            Text(
              'ORDEN DE SERVICIO · ${orderAgeEyebrow(order.fechaIngreso, state.now)}',
              style: inter(9, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(order.folio,
                      style: barlow(28, weight: FontWeight.w800, height: 1)),
                ),
                StatusChip(status: order.estado),
                const SizedBox(width: 6),
                Text(order.prioridad.label.toUpperCase(),
                    style: inter(8, weight: FontWeight.w700, color: C.red, letterSpacing: 0.4)),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              '${vehicle?.descripcion ?? ''} · ${vehicle?.placa ?? ''} · ${client?.nombre ?? ''}',
              style: inter(11, color: C.muted),
            ),
            const SizedBox(height: 12),
            RedButton(
              label: _nextLabel(order, nextStatus),
              icon: Icons.arrow_forward_rounded,
              onTap: () async {
                await state.changeOrderStatus(order!, nextStatus);
                if (context.mounted) {
                  showAppSnack(context, 'Estado actualizado: ${nextStatus.label}');
                }
              },
            ),
            const SizedBox(height: 12),
            _WorkflowCard(
              order: order,
              progress: progress,
              onStatus: (status) async {
                await state.changeOrderStatus(order!, status);
                if (context.mounted) {
                  showAppSnack(context, 'Estado actualizado: ${status.label}');
                }
              },
            ),
            _ReceptionCard(order: order, client: client, vehicle: vehicle),
            _LaborCard(order: order, items: laborItems),
            _PartsCard(order: order, items: partItems),
            _PaymentsCard(order: order, payments: payments),
            _SummaryCard(
              order: order,
              total: total,
              paid: paid,
              balance: balance,
              labor: state.laborOf(order),
              parts: state.partsOf(order),
              progress: progress,
            ),
            _AssignmentCard(order: order, mechanic: mechanic),
            _DeleteCard(order: order),
          ],
        ),
      ),
    );
  }

  String _nextLabel(ServiceOrder order, OrderStatus next) {
    switch (order.estado) {
      case OrderStatus.recibida:
        return 'Iniciar diagnóstico';
      case OrderStatus.diagnostico:
        return 'Pasar a reparación';
      case OrderStatus.reparacion:
        return 'Pasar a lista para entregar';
      case OrderStatus.lista:
        return 'Marcar como entregada';
      case OrderStatus.entregada:
        return 'Reabrir orden';
      case OrderStatus.cancelada:
        return 'Reactivar orden';
    }
  }
}

class _BackLink extends StatelessWidget {
  const _BackLink({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            const Icon(Icons.arrow_back_rounded, size: 14, color: C.muted),
            const SizedBox(width: 4),
            Text(label, style: inter(11.5, weight: FontWeight.w500, color: C.muted)),
          ],
        ),
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.order});
  final ServiceOrder order;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: C.line),
        boxShadow: C.cardShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Column(
          children: [
            _row(Icons.print_outlined, 'Imprimir', C.ink2, () {
              showReceiptDialog(context, order);
            }),
            const Divider(height: 1, color: C.lineSoft),
            _row(Icons.edit_outlined, 'Editar', C.ink2, () async {
              await showNewOrderDialog(context, order: order);
            }),
            const Divider(height: 1, color: C.lineSoft),
            _row(Icons.delete_outline_rounded, 'Eliminar', C.red, () async {
              final confirmed = await showConfirmDialog(
                context,
                eyebrow: 'ORDEN',
                title: '¿Eliminar ${order.folio}?',
                message:
                    'Se eliminarán los trabajos, repuestos y pagos registrados. El stock de los repuestos se devolverá al inventario.',
              );
              if (confirmed && context.mounted) {
                await AppScope.of(context).deleteOrder(order);
                if (context.mounted) Navigator.of(context).pop();
              }
            }),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 37,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
            Text(label, style: inter(11.5, weight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}

class _WorkflowCard extends StatelessWidget {
  const _WorkflowCard({
    required this.order,
    required this.progress,
    required this.onStatus,
  });

  final ServiceOrder order;
  final double progress;
  final ValueChanged<OrderStatus> onStatus;

  @override
  Widget build(BuildContext context) {
    final steps = [
      OrderStatus.recibida,
      OrderStatus.diagnostico,
      OrderStatus.reparacion,
      OrderStatus.lista,
      OrderStatus.entregada,
    ];
    final current = order.estado == OrderStatus.cancelada
        ? -1
        : steps.indexOf(order.estado);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FLUJO DE TRABAJO',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text('Estado de la orden',
                    style: barlow(18, weight: FontWeight.w800, height: 1.05)),
              ),
              _StatusEditor(order: order, onStatus: onStatus),
            ],
          ),
          const SizedBox(height: 14),
          if (order.estado == OrderStatus.cancelada)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: C.greySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('Orden cancelada',
                  style: inter(11.5, weight: FontWeight.w600, color: C.grey)),
            )
          else
            _Stepper(steps: steps, current: current),
          const SizedBox(height: 13),
          const Divider(height: 1, color: C.lineSoft),
          const SizedBox(height: 10),
          Wrap(
            spacing: 13,
            runSpacing: 7,
            children: [
              _dateLine(Icons.calendar_today_outlined,
                  'Entrada: ${dateMedium(order.fechaIngreso)}'),
              _dateLine(Icons.schedule_rounded,
                  'Estimada: ${order.fechaEstimada == null ? '—' : dateMedium(order.fechaEstimada!)}'),
              _dateLine(Icons.check_circle_outline_rounded,
                  'Entrega: ${order.fechaEntrega == null ? 'Pendiente' : dateMedium(order.fechaEntrega!)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dateLine(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: C.muted),
        const SizedBox(width: 4),
        Text(text, style: inter(9, color: C.muted)),
      ],
    );
  }
}

class _StatusEditor extends StatefulWidget {
  const _StatusEditor({required this.order, required this.onStatus});
  final ServiceOrder order;
  final ValueChanged<OrderStatus> onStatus;

  @override
  State<_StatusEditor> createState() => _StatusEditorState();
}

class _StatusEditorState extends State<_StatusEditor> {
  late OrderStatus _selected = widget.order.estado;

  @override
  void didUpdateWidget(covariant _StatusEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.order.estado != widget.order.estado) {
      _selected = widget.order.estado;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 33,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: C.line),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<OrderStatus>(
              value: _selected,
              isDense: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  size: 15, color: C.muted),
              style: inter(10.5, weight: FontWeight.w500),
              items: OrderStatus.values
                  .map((s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.label, style: inter(10.5)),
                      ))
                  .toList(),
              onChanged: (s) {
                if (s != null) setState(() => _selected = s);
              },
            ),
          ),
        ),
        const SizedBox(width: 6),
        GhostButton(
          label: 'Actualizar',
          height: 33,
          fontSize: 10.5,
          onTap: _selected == widget.order.estado
              ? null
              : () => widget.onStatus(_selected),
        ),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.steps, required this.current});
  final List<OrderStatus> steps;
  final int current;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final pad = constraints.maxWidth / 10;
        return Column(
          children: [
            SizedBox(
              height: 28,
              child: Stack(
                children: [
                  Positioned(
                    left: pad,
                    right: pad,
                    top: 13,
                    child: Row(
                      children: [
                        for (var i = 0; i < steps.length - 1; i++)
                          Expanded(
                            child: Container(
                              height: 2,
                              color: i < current ? C.red : const Color(0xFFE5E1DA),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < steps.length; i++)
                        Expanded(
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: _circle(i),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < steps.length; i++)
                  Expanded(
                    child: Text(
                      _shortLabel(steps[i]),
                      textAlign: TextAlign.center,
                      style: inter(7.5,
                          weight: i == current ? FontWeight.w700 : FontWeight.w500,
                          color: i == current ? C.red : C.muted,
                          height: 1.2),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _circle(int index) {
    if (index < current) {
      return Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(color: C.red, shape: BoxShape.circle),
        child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
      );
    }
    if (index == current) {
      return Container(
        width: 26,
        height: 26,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: C.red, width: 1.6),
        ),
        child: const DecoratedBox(
          decoration: BoxDecoration(color: C.red, shape: BoxShape.circle),
        ),
      );
    }
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: C.surface3,
        shape: BoxShape.circle,
        border: Border.all(color: C.line),
      ),
      child: Text('${index + 1}',
          style: inter(9, weight: FontWeight.w600, color: C.muted2)),
    );
  }

  String _shortLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.recibida:
        return 'Recibida';
      case OrderStatus.diagnostico:
        return 'En diagnóstico';
      case OrderStatus.reparacion:
        return 'En reparación';
      case OrderStatus.lista:
        return 'Lista para entregar';
      case OrderStatus.entregada:
        return 'Entregada';
      case OrderStatus.cancelada:
        return 'Cancelada';
    }
  }
}

class _ReceptionCard extends StatelessWidget {
  const _ReceptionCard({
    required this.order,
    required this.client,
    required this.vehicle,
  });

  final ServiceOrder order;
  final Client? client;
  final Vehicle? vehicle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('RECEPCIÓN',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 3),
          Text('Cliente y vehículo',
              style: barlow(18, weight: FontWeight.w800, height: 1.05)),
          const SizedBox(height: 10),
          InkWell(
            onTap: client == null
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => ClientDetailScreen(clientId: client!.id)),
                    ),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  AvatarBox(name: client?.nombre ?? '?', size: 34),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CLIENTE',
                            style: inter(7,
                                weight: FontWeight.w700,
                                color: C.muted,
                                letterSpacing: 0.7)),
                        const SizedBox(height: 2),
                        Text(client?.nombre ?? '—',
                            style: inter(11.5, weight: FontWeight.w700)),
                        const SizedBox(height: 1),
                        Text(client?.telefono ?? '',
                            style: inter(9, color: C.muted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 17, color: C.muted2),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: C.lineSoft),
          InkWell(
            onTap: vehicle == null
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => VehicleDetailScreen(vehicleId: vehicle!.id)),
                    ),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: C.redSoft,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: const Color(0xFFF0D7D8)),
                    ),
                    child: const Icon(Icons.directions_car_outlined,
                        size: 17, color: C.red),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('VEHÍCULO',
                            style: inter(7,
                                weight: FontWeight.w700,
                                color: C.muted,
                                letterSpacing: 0.7)),
                        const SizedBox(height: 2),
                        Text(vehicle?.placa ?? '—',
                            style: inter(11.5, weight: FontWeight.w700)),
                        const SizedBox(height: 1),
                        Text(
                          '${vehicle?.descripcion ?? ''} ${vehicle?.anio ?? ''} · ${vehicle == null ? '' : '${km(vehicle!.km)} km'}',
                          style: inter(9, color: C.muted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 17, color: C.muted2),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _noteBlock(
            icon: Icons.warning_amber_rounded,
            eyebrow: 'PROBLEMA REPORTADO',
            text: order.problema?.isNotEmpty == true
                ? order.problema!
                : 'Sin problema reportado.',
          ),
          const SizedBox(height: 9),
          _noteBlock(
            icon: Icons.build_outlined,
            eyebrow: 'DIAGNÓSTICO',
            text: order.diagnostico?.isNotEmpty == true
                ? order.diagnostico!
                : 'Pendiente de diagnóstico.',
          ),
          if (order.nota?.isNotEmpty == true) ...[
            const SizedBox(height: 11),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              decoration: const BoxDecoration(
                color: C.surface2,
                border: Border(left: BorderSide(color: C.red, width: 2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NOTAS INTERNAS',
                      style: inter(7.5,
                          weight: FontWeight.w700,
                          color: C.red,
                          letterSpacing: 0.7)),
                  const SizedBox(height: 3),
                  Text(order.nota!, style: inter(10.5, color: C.ink2, height: 1.4)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _noteBlock({
    required IconData icon,
    required String eyebrow,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
            color: C.redSoft2,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: const Color(0xFFF2DADB)),
          ),
          child: Icon(icon, size: 14, color: C.red),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow,
                  style: inter(7.5,
                      weight: FontWeight.w700, color: C.muted, letterSpacing: 0.7)),
              const SizedBox(height: 2),
              Text(text, style: inter(10.5, color: C.ink2, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}

class _LaborCard extends StatelessWidget {
  const _LaborCard({required this.order, required this.items});
  final ServiceOrder order;
  final List<OrderItem> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('MANO DE OBRA',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text('Trabajos realizados',
                    style: barlow(18, weight: FontWeight.w800, height: 1.05)),
              ),
              GhostButton(
                label: 'Agregar trabajo',
                icon: Icons.add_rounded,
                onTap: () async {
                  await showAddLaborDialog(context, order);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text('TRABAJO REALIZADO',
                    style: inter(7.5,
                        weight: FontWeight.w700, color: C.muted, letterSpacing: 0.7)),
              ),
              Text('CANTIDAD × PRECIO',
                  style: inter(7.5,
                      weight: FontWeight.w700, color: C.muted, letterSpacing: 0.7)),
            ],
          ),
          const SizedBox(height: 6),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text('Sin trabajos registrados.', style: inter(10.5, color: C.muted)),
            ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.descripcion,
                            style: inter(10.5, weight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text('Mano de obra',
                            style: inter(8.5, color: C.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${item.cantidad} × ${money(item.precioUnitario)}',
                      style: inter(9.5)),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () async {
                      await AppScope.of(context).deleteItem(item);
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.delete_outline_rounded,
                          size: 13, color: C.muted2),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 2),
        ],
      ),
    );
  }
}

class _PartsCard extends StatelessWidget {
  const _PartsCard({required this.order, required this.items});
  final ServiceOrder order;
  final List<OrderItem> items;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('INVENTARIO',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text('Repuestos utilizados',
                    style: barlow(18, weight: FontWeight.w800, height: 1.05)),
              ),
              GhostButton(
                label: 'Agregar repuesto',
                icon: Icons.add_rounded,
                onTap: () async {
                  await showAddPartDialog(context, order);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                flex: 4,
                child: Text('REPUESTO',
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 7.5,
                        fontWeight: FontWeight.w700,
                        color: C.muted,
                        letterSpacing: 0.7)),
              ),
              const SizedBox(
                width: 28,
                child: Text('CANT.',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 7.5,
                        fontWeight: FontWeight.w700,
                        color: C.muted,
                        letterSpacing: 0.5)),
              ),
              const SizedBox(
                width: 58,
                child: Text('PRECIO',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 7.5,
                        fontWeight: FontWeight.w700,
                        color: C.muted,
                        letterSpacing: 0.5)),
              ),
              const SizedBox(
                width: 62,
                child: Text('SUBTOTAL',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 7.5,
                        fontWeight: FontWeight.w700,
                        color: C.muted,
                        letterSpacing: 0.5)),
              ),
              const SizedBox(width: 18),
            ],
          ),
          const SizedBox(height: 6),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text('Sin repuestos utilizados.', style: inter(10.5, color: C.muted)),
            ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.descripcion,
                            overflow: TextOverflow.ellipsis,
                            style: inter(10, weight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(
                          item.repuestoId == null
                              ? 'Servicio de mostrador'
                              : '${state.part(item.repuestoId)?.codigo ?? ''} · stock actual: ${state.part(item.repuestoId)?.stock ?? 0}',
                          overflow: TextOverflow.ellipsis,
                          style: inter(7.5, color: C.muted),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text('${item.cantidad}',
                        textAlign: TextAlign.right, style: inter(9.5)),
                  ),
                  SizedBox(
                    width: 58,
                    child: Text(money(item.precioUnitario),
                        textAlign: TextAlign.right, style: inter(9)),
                  ),
                  SizedBox(
                    width: 62,
                    child: Text(money(item.subtotal),
                        textAlign: TextAlign.right,
                        style: inter(9.5, weight: FontWeight.w600)),
                  ),
                  SizedBox(
                    width: 18,
                    child: InkWell(
                      onTap: () async {
                        await state.deleteItem(item);
                      },
                      child: const Icon(Icons.delete_outline_rounded,
                          size: 13, color: C.muted2),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 2),
        ],
      ),
    );
  }
}

class _PaymentsCard extends StatelessWidget {
  const _PaymentsCard({required this.order, required this.payments});
  final ServiceOrder order;
  final List<Payment> payments;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PAGOS',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text('Historial de pagos',
                    style: barlow(18, weight: FontWeight.w800, height: 1.05)),
              ),
              GhostButton(
                label: 'Registrar pago',
                icon: Icons.add_rounded,
                onTap: () async {
                  await showPaymentDialog(context, order);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                width: 72,
                child: Text('FECHA',
                    style: inter(7.5,
                        weight: FontWeight.w700, color: C.muted, letterSpacing: 0.7)),
              ),
              SizedBox(
                width: 66,
                child: Text('MÉTODO',
                    style: inter(7.5,
                        weight: FontWeight.w700, color: C.muted, letterSpacing: 0.7)),
              ),
              Expanded(
                child: Text('NOTA',
                    style: inter(7.5,
                        weight: FontWeight.w700, color: C.muted, letterSpacing: 0.7)),
              ),
              SizedBox(
                width: 65,
                child: Text('MONTO',
                    textAlign: TextAlign.right,
                    style: inter(7.5,
                        weight: FontWeight.w700, color: C.muted, letterSpacing: 0.7)),
              ),
              const SizedBox(width: 18),
            ],
          ),
          const SizedBox(height: 6),
          if (payments.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text('Sin pagos registrados.', style: inter(10.5, color: C.muted)),
            ),
          for (final payment in payments)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dateShort(payment.fecha), style: inter(9)),
                        Text(timeMedium(payment.fecha),
                            style: inter(7.5, color: C.muted)),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 66,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: C.surface3,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(payment.metodo.label,
                            style: inter(8, color: C.ink2)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      payment.nota ?? '—',
                      overflow: TextOverflow.ellipsis,
                      style: inter(8.5, color: C.ink2),
                    ),
                  ),
                  SizedBox(
                    width: 65,
                    child: Text(money(payment.monto),
                        textAlign: TextAlign.right,
                        style: inter(9,
                            weight: FontWeight.w700, color: C.green)),
                  ),
                  SizedBox(
                    width: 18,
                    child: InkWell(
                      onTap: () async {
                        final ok = await showConfirmDialog(
                          context,
                          eyebrow: 'PAGOS',
                          title: '¿Eliminar este pago?',
                          message:
                              'Se eliminará el pago de ${money(payment.monto)} del historial. El saldo de la orden volverá a aumentar.',
                        );
                        if (ok) await state.deletePayment(payment);
                      },
                      child: const Icon(Icons.delete_outline_rounded,
                          size: 13, color: C.muted2),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.order,
    required this.total,
    required this.paid,
    required this.balance,
    required this.labor,
    required this.parts,
    required this.progress,
  });

  final ServiceOrder order;
  final int total;
  final int paid;
  final int balance;
  final int labor;
  final int parts;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('RESUMEN',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 3),
          Text('Total de la orden',
              style: barlow(18, weight: FontWeight.w800, height: 1.05)),
          const SizedBox(height: 11),
          _row('Mano de obra', money(labor)),
          const SizedBox(height: 6),
          _row('Repuestos', money(parts)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 9),
            child: Divider(height: 1, color: C.lineSoft),
          ),
          Row(
            children: [
              Expanded(
                child: Text('Total',
                    style: inter(11.5, weight: FontWeight.w600, color: C.ink2)),
              ),
              Text(money(total),
                  style: barlow(22, weight: FontWeight.w700, height: 1)),
            ],
          ),
          const SizedBox(height: 7),
          _row('Pagado', money(paid), valueColor: C.green),
          const SizedBox(height: 4),
          _row('Saldo pendiente', money(balance),
              valueColor: C.red, bold: true, valueSize: 14),
          const SizedBox(height: 9),
          ProgressLine(
            value: progress,
            height: 5,
            color: C.green,
            background: const Color(0xFFE6F2EC),
          ),
          const SizedBox(height: 5),
          Text('${(progress * 100).round()}% pagado',
              style: inter(8.5, color: C.green)),
          const SizedBox(height: 10),
          RedButton(
            label: 'Registrar pago',
            icon: Icons.account_balance_wallet_outlined,
            height: 38,
            fontSize: 13,
            onTap: () async {
              await showPaymentDialog(context, order);
            },
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value,
      {Color valueColor = C.ink, bool bold = false, double valueSize = 11}) {
    return Row(
      children: [
        Expanded(child: Text(label, style: inter(10.5, color: C.muted))),
        Text(value,
            style: inter(valueSize,
                weight: bold ? FontWeight.w700 : FontWeight.w600,
                color: valueColor)),
      ],
    );
  }
}

class _AssignmentCard extends StatelessWidget {
  const _AssignmentCard({required this.order, required this.mechanic});
  final ServiceOrder order;
  final Mechanic? mechanic;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ASIGNACIÓN',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 3),
          Text('Mecánico responsable',
              style: barlow(18, weight: FontWeight.w800, height: 1.05)),
          const SizedBox(height: 9),
          if (mechanic != null)
            Row(
              children: [
                MechanicAvatar(mechanic: mechanic!, size: 36),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(mechanic!.nombre,
                          style: inter(11.5, weight: FontWeight.w700)),
                      const SizedBox(height: 1),
                      Text(mechanic!.especialidad,
                          style: inter(9, color: C.muted)),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 9, color: C.red),
                          const SizedBox(width: 3),
                          Text(mechanic!.telefono,
                              style: inter(9, color: C.red)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 9),
            child: Divider(height: 1, color: C.lineSoft),
          ),
          _kv('Prioridad', order.prioridad.label.toUpperCase(),
              valueColor: priorityColor(order.prioridad)),
          _kv('Kilometraje de entrada', '${km(order.kmEntrada)} km'),
          _kv('Entrada', dateMedium(order.fechaIngreso)),
          _kv('Entrega estimada',
              order.fechaEstimada == null ? '—' : dateMedium(order.fechaEstimada!)),
        ],
      ),
    );
  }

  Widget _kv(String label, String value, {Color valueColor = C.ink}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: inter(9.5, color: C.muted))),
          Text(value,
              style: inter(9.5, weight: FontWeight.w600, color: valueColor)),
        ],
      ),
    );
  }
}

class _DeleteCard extends StatelessWidget {
  const _DeleteCard({required this.order});
  final ServiceOrder order;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Eliminar orden',
              style: inter(11.5, weight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(
            'Se eliminarán trabajos, repuestos y pagos. El stock de repuestos se devolverá al inventario.',
            style: inter(9.5, color: C.muted, height: 1.4),
          ),
          const SizedBox(height: 9),
          GhostButton(
            label: 'Eliminar',
            icon: Icons.delete_outline_rounded,
            danger: true,
            onTap: () async {
              final confirmed = await showConfirmDialog(
                context,
                eyebrow: 'ORDEN',
                title: '¿Eliminar ${order.folio}?',
                message:
                    'Esta acción no se puede deshacer. Se eliminarán los trabajos, repuestos y pagos registrados.',
              );
              if (confirmed && context.mounted) {
                await AppScope.of(context).deleteOrder(order);
                if (context.mounted) Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
  }
}
