import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/form_dialogs.dart';
import '../widgets/order_dialogs.dart';
import '../widgets/ui.dart';
import 'client_detail_screen.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final _search = TextEditingController();
  String _query = '';
  bool _onlyBalance = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final q = _query.trim().toLowerCase();
    final filtered = state.clients.where((c) {
      if (_onlyBalance && state.balanceOfClient(c.id) == 0) return false;
      if (q.isEmpty) return true;
      return [c.nombre, c.telefono, c.email ?? '', c.direccion ?? '']
          .join(' ')
          .toLowerCase()
          .contains(q);
    }).toList();

    return PageScaffold(
      current: 'clientes',
      pageName: 'Clientes',
      onNewOrder: () => _newOrder(context),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('DIRECTORIO',
                style: inter(9.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
            const SizedBox(height: 5),
            Text('Clientes',
                style: barlow(33, weight: FontWeight.w800, height: 0.98)),
            const SizedBox(height: 7),
            Text('Datos de contacto, vehículos e historial de cada cliente.',
                style: inter(12.5, color: C.muted, height: 1.45)),
            const SizedBox(height: 15),
            RedButton(
              label: 'Nuevo cliente',
              icon: Icons.add_rounded,
              onTap: () async {
                final created = await showClientDialog(context);
                if (created != null && mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => ClientDetailScreen(clientId: created.id)),
                  );
                }
              },
            ),
            const SizedBox(height: 14),
            StatCard(
              label: 'Clientes registrados',
              value: '${state.clients.length}',
              sub: '${state.clients.where((c) => state.vehiclesOfClient(c.id).isNotEmpty).length} con vehículos',
            ),
            StatCard(
              label: 'Con saldo pendiente',
              value: '${state.clientsWithBalance.length}',
              sub: '${money(state.totalBalance)} por cobrar',
            ),
            StatCard(
              label: 'Vehículos en cartera',
              value: '${state.vehicles.length}',
              sub: '${state.orders.length} órdenes históricas',
            ),
            const SizedBox(height: 4),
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
                            hint: 'Buscar por nombre, teléfono, correo o dirección…',
                            controller: _search,
                            onChanged: (v) => setState(() => _query = v),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              SizedBox(
                                width: 22,
                                height: 22,
                                child: Checkbox(
                                  value: _onlyBalance,
                                  onChanged: (v) => setState(() => _onlyBalance = v ?? false),
                                  side: const BorderSide(color: C.muted2, width: 1.2),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4)),
                                  activeColor: C.red,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('Solo con saldo pendiente',
                                  style: inter(10.5, color: C.ink2)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _ClientTable(clients: filtered, state: state),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: C.lineSoft)),
                      ),
                      child: Text(
                        'Mostrando ${filtered.length} de ${state.clients.length} clientes',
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

  void _newOrder(BuildContext context) {
    showNewOrderDialog(context);
  }
}

class _ClientTable extends StatelessWidget {
  const _ClientTable({required this.clients, required this.state});
  final List<Client> clients;
  final AppState state;

  static const _widths = [195.0, 245.0];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: _widths[0] + _widths[1] + 24,
        child: Column(
          children: [
            Container(
              height: 34,
              decoration: const BoxDecoration(
                color: C.surface3,
                border: Border(
                  top: BorderSide(color: C.line),
                  bottom: BorderSide(color: C.line),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _header('CLIENTE', _widths[0]),
                  _header('CONTACTO', _widths[1]),
                ],
              ),
            ),
            if (clients.isEmpty)
              Padding(
                padding: const EdgeInsets.all(26),
                child: Text('No hay clientes que coincidan.',
                    style: inter(11.5, color: C.muted)),
              ),
            for (final client in clients)
              InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => ClientDetailScreen(clientId: client.id)),
                ),
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: C.lineSoft)),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: _widths[0],
                        child: Row(
                          children: [
                            AvatarBox(name: client.nombre, size: 36),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(client.nombre,
                                      overflow: TextOverflow.ellipsis,
                                      style: inter(11.5,
                                          weight: FontWeight.w700, height: 1.1)),
                                  const SizedBox(height: 3),
                                  Text(client.email ?? 'Sin correo registrado',
                                      overflow: TextOverflow.ellipsis,
                                      style: inter(9, color: C.muted)),
                                ],
                              ),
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
                            Text(client.telefono,
                                style: inter(9.5, color: C.ink2)),
                            const SizedBox(height: 3),
                            Text(client.direccion ?? 'Sin dirección',
                                overflow: TextOverflow.ellipsis,
                                style: inter(9, color: C.muted)),
                          ],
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

  Widget _header(String text, double width) => SizedBox(
        width: width,
        child: Text(text,
            style: inter(8, weight: FontWeight.w700, color: C.muted, letterSpacing: 0.7)),
      );
}
