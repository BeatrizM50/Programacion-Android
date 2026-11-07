import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/order_dialogs.dart';
import '../widgets/ui.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _search = TextEditingController();
  String _query = '';
  String _status = 'todas';
  int? _mechanicId;
  Priority? _priority;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<ServiceOrder> _filtered(AppState state) {
    final q = _query.trim().toLowerCase();
    return state.sortedOrders.where((o) {
      final client = state.client(o.clienteId);
      final vehicle = state.vehicle(o.vehiculoId);
      final haystack = [
        o.folio,
        client?.nombre ?? '',
        client?.telefono ?? '',
        vehicle?.placa ?? '',
        vehicle?.marca ?? '',
        vehicle?.modelo ?? '',
      ].join(' ').toLowerCase();
      if (q.isNotEmpty && !haystack.contains(q)) return false;
      if (_status == 'abiertas' && !o.estado.isOpen) return false;
      if (_status != 'todas' && _status != 'abiertas' && o.estado.db != _status) {
        return false;
      }
      if (_mechanicId != null && o.mecanicoId != _mechanicId) return false;
      if (_priority != null && o.prioridad != _priority) return false;
      return true;
    }).toList();
  }

  void _clear() {
    setState(() {
      _query = '';
      _search.clear();
      _status = 'todas';
      _mechanicId = null;
      _priority = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final filtered = _filtered(state);
    return PageScaffold(
      current: 'ordenes',
      pageName: 'Órdenes',
      onNewOrder: () async {
        final order = await showNewOrderDialog(context);
        if (order != null && mounted) {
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
            Text('OPERACIÓN',
                style: inter(9.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
            const SizedBox(height: 5),
            Text('Órdenes de servicio',
                style: barlow(33, weight: FontWeight.w800, height: 0.98)),
            const SizedBox(height: 7),
            Text('Controla el ingreso, el avance y la entrega de cada vehículo.',
                style: inter(12.5, color: C.muted, height: 1.45)),
            const SizedBox(height: 15),
            RedButton(
              label: 'Nueva orden',
              icon: Icons.add_rounded,
              onTap: () async {
                final order = await showNewOrderDialog(context);
                if (order != null && mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => OrderDetailScreen(orderId: order.id)),
                  );
                }
              },
            ),
            const SizedBox(height: 14),
            _StatusFilters(
              state: state,
              current: _status,
              onChanged: (value) => setState(() => _status = value),
            ),
            const SizedBox(height: 12),
            Container(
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
                      padding: const EdgeInsets.fromLTRB(10, 10, 10, 9),
                      child: Column(
                        children: [
                          SearchBox(
                            hint: 'Buscar por folio, cliente, matrícula o marca…',
                            controller: _search,
                            onChanged: (v) => setState(() => _query = v),
                          ),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _MiniSelect<int?>(
                                  icon: Icons.person_outline_rounded,
                                  label: _mechanicId == null
                                      ? 'Todos los mec.'
                                      : state.mechanic(_mechanicId)!.nombre.split(' ').first,
                                  value: _mechanicId,
                                  items: [
                                    (null, 'Todos los mec.'),
                                    for (final m in state.mechanics) (m.id, m.nombre),
                                  ],
                                  onChanged: (v) => setState(() => _mechanicId = v),
                                ),
                                const SizedBox(width: 8),
                                _MiniSelect<Priority?>(
                                  icon: Icons.filter_alt_outlined,
                                  label: _priority?.label ?? 'Toda prioridad',
                                  value: _priority,
                                  items: [
                                    (null, 'Toda prioridad'),
                                    for (final p in Priority.values) (p, p.label),
                                  ],
                                  onChanged: (v) => setState(() => _priority = v),
                                ),
                                const SizedBox(width: 8),
                                GhostButton(
                                  label: 'Limpiar',
                                  height: 34,
                                  fontSize: 11,
                                  onTap: _clear,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    _OrderTable(
                      orders: filtered,
                      state: state,
                      onTap: (order) => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => OrderDetailScreen(orderId: order.id)),
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: C.lineSoft)),
                      ),
                      child: Text(
                        'Mostrando ${filtered.length} de ${state.orders.length} órdenes',
                        style: inter(11, color: C.muted),
                      ),
                    ),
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

class _StatusFilters extends StatelessWidget {
  const _StatusFilters({
    required this.state,
    required this.current,
    required this.onChanged,
  });

  final AppState state;
  final String current;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = <(String, String, int)>[
      ('todas', 'Todas', state.orders.length),
      ('abiertas', 'Abiertas', state.activeOrders.length),
      for (final status in OrderStatus.values)
        (status.db, status.label, state.statusCount(status)),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in items) ...[
            _FilterChip(
              label: item.$2,
              count: item.$3,
              active: current == item.$1,
              onTap: () => onChanged(item.$1),
            ),
            const SizedBox(width: 7),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 31,
        padding: const EdgeInsets.only(left: 11, right: 5),
        decoration: BoxDecoration(
          color: active ? C.ink : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: active ? C.ink : C.line),
          boxShadow: active
              ? const [BoxShadow(color: Color(0x1A000000), blurRadius: 5, offset: Offset(0, 2))]
              : null,
        ),
        child: Row(
          children: [
            Text(label,
                style: inter(10.5,
                    weight: FontWeight.w600, color: active ? Colors.white : C.ink2)),
            const SizedBox(width: 6),
            Container(
              constraints: const BoxConstraints(minWidth: 18),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? Colors.white24 : C.surface3,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text('$count',
                  style: inter(9,
                      weight: FontWeight.w700,
                      color: active ? Colors.white : C.muted)),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniSelect<T> extends StatelessWidget {
  const _MiniSelect({
    required this.icon,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final T value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      tooltip: '',
      onSelected: onChanged,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: C.line),
      ),
      itemBuilder: (_) => [
        for (final item in items)
          PopupMenuItem<T>(
            value: item.$1,
            height: 40,
            child: Text(item.$2, style: inter(12)),
          ),
      ],
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: C.line),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: C.muted),
            const SizedBox(width: 6),
            Text(label, style: inter(10.5, weight: FontWeight.w500, color: C.ink2)),
            const SizedBox(width: 5),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: C.muted),
          ],
        ),
      ),
    );
  }
}

class _OrderTable extends StatelessWidget {
  const _OrderTable({
    required this.orders,
    required this.state,
    required this.onTap,
  });

  final List<ServiceOrder> orders;
  final AppState state;
  final ValueChanged<ServiceOrder> onTap;

  static const _widths = [190.0, 165.0, 105.0, 70.0, 60.0];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: _widths.reduce((a, b) => a + b) + 24,
        child: Column(
          children: [
            Container(
              height: 34,
              decoration: const BoxDecoration(
                color: C.surface3,
                border: Border(
                    top: BorderSide(color: C.line),
                    bottom: BorderSide(color: C.line)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _header('ORDEN', _widths[0]),
                  _header('CLIENTE / VEHÍCULO', _widths[1]),
                  _header('ESTADO', _widths[2]),
                  _header('PRIORIDAD', _widths[3]),
                  _header('MEC.', _widths[4]),
                ],
              ),
            ),
            if (orders.isEmpty)
              Padding(
                padding: const EdgeInsets.all(28),
                child: Text('No hay órdenes que coincidan con los filtros.',
                    style: inter(12, color: C.muted)),
              ),
            for (final order in orders)
              InkWell(
                onTap: () => onTap(order),
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: C.lineSoft)),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: _widths[0],
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(order.folio,
                                      overflow: TextOverflow.ellipsis,
                                      style: inter(11.5,
                                          weight: FontWeight.w700, height: 1.1)),
                                ),
                                if (_isLate(order)) ...[
                                  const SizedBox(width: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: C.redSoft,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text('ATRASADA',
                                        style: inter(6.5,
                                            weight: FontWeight.w700,
                                            color: C.red)),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              orderDateLabel(order.fechaIngreso, state.now),
                              style: inter(9.5, color: C.muted),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: _widths[1],
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(state.client(order.clienteId)?.nombre ?? '—',
                                overflow: TextOverflow.ellipsis,
                                style: inter(11.5, weight: FontWeight.w600, height: 1.1)),
                            const SizedBox(height: 3),
                            Text(
                              '${state.vehicle(order.vehiculoId)?.placa ?? ''} · ${state.vehicle(order.vehiculoId)?.descripcion ?? ''}',
                              overflow: TextOverflow.ellipsis,
                              style: inter(9.5, color: C.muted),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: _widths[2],
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: StatusChip(status: order.estado),
                        ),
                      ),
                      SizedBox(
                        width: _widths[3],
                        child: Text(
                          order.prioridad.label.toUpperCase(),
                          style: inter(8,
                              weight: FontWeight.w700,
                              color: priorityColor(order.prioridad),
                              letterSpacing: 0.3),
                        ),
                      ),
                      SizedBox(
                        width: _widths[4],
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: state.mechanic(order.mecanicoId) == null
                              ? const SizedBox.shrink()
                              : MechanicAvatar(
                                  mechanic: state.mechanic(order.mecanicoId)!,
                                  size: 26,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _isLate(ServiceOrder order) =>
      !order.estado.isClosed &&
      order.fechaEstimada != null &&
      order.fechaEstimada!.isBefore(state.now);

  Widget _header(String text, double width) => SizedBox(
        width: width,
        child: Text(text,
            style: inter(8, weight: FontWeight.w700, color: C.muted, letterSpacing: 0.7)),
      );
}
