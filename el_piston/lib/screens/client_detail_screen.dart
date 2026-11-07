import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/dialog_base.dart';
import '../widgets/form_dialogs.dart';
import '../widgets/order_dialogs.dart';
import '../widgets/ui.dart';
import 'order_detail_screen.dart';
import 'vehicle_detail_screen.dart';

class ClientDetailScreen extends StatelessWidget {
  const ClientDetailScreen({super.key, required this.clientId});
  final int clientId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final client = state.client(clientId);
    if (client == null) {
      return PageScaffold(
        current: 'clientes',
        pageName: 'Detalle de cliente',
        child: Center(
          child: Text('Este cliente ya no existe.', style: inter(13, color: C.muted)),
        ),
      );
    }
    final vehicles = state.vehiclesOfClient(client.id);
    final orders = state.ordersOfClient(client.id);
    final open = state.openCountOfClient(client.id);
    final balance = state.balanceOfClient(client.id);
    final total = state.totalBilledOfClient(client.id);

    return PageScaffold(
      current: 'clientes',
      pageName: 'Detalle de cliente',
      onNewOrder: () async {
        final created = await showNewOrderDialog(
          context,
          presetClientId: client.id,
        );
        if (created != null && context.mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: created.id)),
          );
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    const Icon(Icons.arrow_back_rounded, size: 14, color: C.muted),
                    const SizedBox(width: 4),
                    Text('Clientes',
                        style: inter(11.5, weight: FontWeight.w500, color: C.muted)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 9),
            GhostButton(
              label: 'Editar',
              icon: Icons.edit_outlined,
              expand: true,
              height: 38,
              fontSize: 12,
              onTap: () async {
                await showClientDialog(context, client: client);
              },
            ),
            const SizedBox(height: 7),
            GhostButton(
              label: 'Agregar vehículo',
              icon: Icons.add_rounded,
              expand: true,
              height: 38,
              fontSize: 12,
              onTap: () async {
                await showVehicleDialog(context, presetClientId: client.id);
              },
            ),
            const SizedBox(height: 8),
            RedButton(
              label: 'Nueva orden',
              icon: Icons.add_rounded,
              onTap: () async {
                final created = await showNewOrderDialog(
                  context,
                  presetClientId: client.id,
                );
                if (created != null && context.mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => OrderDetailScreen(orderId: created.id)),
                  );
                }
              },
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                AvatarBox(
                  name: client.nombre,
                  size: 62,
                  radius: 15,
                  fontSize: 21,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CLIENTE DESDE ${dateMedium(client.creadoEn).toUpperCase()}',
                        style: inter(8,
                            weight: FontWeight.w700, color: C.red, letterSpacing: 0.9),
                      ),
                      const SizedBox(height: 3),
                      Text(client.nombre,
                          style: barlow(27, weight: FontWeight.w800, height: 1)),
                      const SizedBox(height: 4),
                      Text(
                        '${client.telefono} · ${client.direccion ?? 'Sin dirección'}',
                        style: inter(9.5, color: C.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 7,
              runSpacing: 6,
              children: [
                _DarkChip(label: '$open orden(es) abierta(s)'),
                if (balance > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: C.redSoft,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text('${money(balance)} pendiente',
                        style: inter(8.5, weight: FontWeight.w700, color: C.red)),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            StatCard(
              label: 'Vehículos',
              value: '${vehicles.length}',
              sub: vehicles.isEmpty
                  ? 'Sin vehículos registrados'
                  : vehicles.map((v) => v.placa).join(' · '),
            ),
            StatCard(
              label: 'Órdenes históricas',
              value: '${orders.length}',
              sub: '$open actualmente abiertas',
            ),
            StatCard(
              label: 'Total facturado',
              value: money(total),
              sub: 'En todas las visitas',
            ),
            StatCard(
              label: 'Saldo pendiente',
              value: money(balance),
              sub: balance > 0 ? 'Requiere seguimiento' : 'Sin saldo pendiente',
              valueColor: balance > 0 ? C.red : C.ink,
            ),
            const SizedBox(height: 4),
            _VehiclesCard(client: client),
            _HistoryCard(orders: orders),
            _ContactCard(client: client),
            _DeleteClientCard(client: client),
          ],
        ),
      ),
    );
  }
}

class _DarkChip extends StatelessWidget {
  const _DarkChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: C.ink,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(label,
          style: inter(8.5, weight: FontWeight.w600, color: Colors.white)),
    );
  }
}

class _VehiclesCard extends StatelessWidget {
  const _VehiclesCard({required this.client});
  final Client client;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final vehicles = state.vehiclesOfClient(client.id);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('GARAJE',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text('Vehículos del cliente',
                    style: barlow(18, weight: FontWeight.w800, height: 1.05)),
              ),
              GhostButton(
                label: 'Agregar vehículo',
                icon: Icons.add_rounded,
                onTap: () async {
                  await showVehicleDialog(context, presetClientId: client.id);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (vehicles.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('Sin vehículos registrados.',
                  style: inter(11, color: C.muted)),
            ),
          for (final vehicle in vehicles) _vehicleCard(context, state, vehicle),
        ],
      ),
    );
  }

  Widget _vehicleCard(BuildContext context, AppState state, Vehicle vehicle) {
    final orders = state.ordersOfVehicle(vehicle.id);
    final open = state.openCountOfVehicle(vehicle.id);
    final last = orders.isEmpty ? null : orders.first.fechaIngreso;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: C.surface2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: C.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PlateChip(placa: vehicle.placa),
              const Spacer(),
              if (open > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: C.ink,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('$open abierta',
                      style: inter(7.5, weight: FontWeight.w600, color: Colors.white)),
                )
              else
                Text('${orders.length} visita(s)',
                    style: inter(8, color: C.muted)),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => VehicleDetailScreen(vehicleId: vehicle.id)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vehicle.descripcion,
                    style: inter(14, weight: FontWeight.w700, height: 1.1)),
                const SizedBox(height: 3),
                Text('${vehicle.anio} · ${km(vehicle.km)} km',
                    style: inter(9.5, color: C.muted)),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(Icons.schedule_rounded, size: 10, color: C.muted),
                    const SizedBox(width: 3),
                    Text(last == null ? 'Sin visitas' : relativeDay(last, state.now),
                        style: inter(8.5, color: C.muted)),
                    const SizedBox(width: 12),
                    const Icon(Icons.assignment_outlined, size: 10, color: C.muted),
                    const SizedBox(width: 3),
                    Text('${orders.length} órdenes', style: inter(8.5, color: C.muted)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: GhostButton(
                  label: 'Ver historial',
                  height: 33,
                  fontSize: 10.5,
                  expand: true,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => VehicleDetailScreen(vehicleId: vehicle.id)),
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: RedButton(
                  label: 'Orden',
                  icon: Icons.add_rounded,
                  height: 33,
                  fontSize: 10.5,
                  onTap: () async {
                    final created = await showNewOrderDialog(
                      context,
                      presetClientId: client.id,
                      presetVehicleId: vehicle.id,
                    );
                    if (created != null && context.mounted) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => OrderDetailScreen(orderId: created.id)),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.orders});
  final List<ServiceOrder> orders;

  static const _widths = [128.0, 112.0, 100.0, 60.0];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('HISTORIAL',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 3),
          Row(
            children: [
              Expanded(
                child: Text('Servicios del cliente',
                    style: barlow(18, weight: FontWeight.w800, height: 1.05)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: C.surface3,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text('${orders.length} órdenes',
                    style: inter(8.5, weight: FontWeight.w600, color: C.ink2)),
              ),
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
                          bottom: BorderSide(color: C.line)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child: Row(
                      children: [
                        _header('ORDEN', _widths[0]),
                        _header('VEHÍCULO', _widths[1]),
                        _header('ESTADO', _widths[2]),
                        _header('MEC.', _widths[3]),
                      ],
                    ),
                  ),
                  if (orders.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: Text('Sin órdenes registradas.',
                          style: inter(10.5, color: C.muted)),
                    ),
                  for (final order in orders)
                    InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => OrderDetailScreen(orderId: order.id)),
                      ),
                      child: Container(
                        height: 45,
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
                                  Text(order.folio,
                                      style: inter(9.5, weight: FontWeight.w700)),
                                  const SizedBox(height: 2),
                                  Text(dateMedium(order.fechaIngreso),
                                      style: inter(8, color: C.muted)),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: _widths[1],
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                      state.vehicle(order.vehiculoId)?.placa ?? '',
                                      style: inter(9, weight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text(
                                      state.vehicle(order.vehiculoId)?.descripcion ?? '',
                                      overflow: TextOverflow.ellipsis,
                                      style: inter(8, color: C.muted)),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: _widths[2],
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: StatusChip(status: order.estado, small: true),
                              ),
                            ),
                            SizedBox(
                              width: _widths[3],
                              child: state.mechanic(order.mecanicoId) == null
                                  ? const SizedBox.shrink()
                                  : MechanicAvatar(
                                      mechanic: state.mechanic(order.mecanicoId)!,
                                      size: 23,
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 2),
        ],
      ),
    );
  }

  Widget _header(String text, double width) => SizedBox(
        width: width,
        child: Text(text,
            style: inter(7.5, weight: FontWeight.w700, color: C.muted, letterSpacing: 0.6)),
      );
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.client});
  final Client client;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CONTACTO',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 3),
          Text('Datos del cliente',
              style: barlow(18, weight: FontWeight.w800, height: 1.05)),
          const SizedBox(height: 11),
          _row(Icons.phone_outlined, 'TELÉFONO', client.telefono),
          const Divider(height: 13, color: C.lineSoft),
          _row(Icons.location_on_outlined, 'DIRECCIÓN',
              client.direccion ?? 'Sin dirección'),
          const Divider(height: 13, color: C.lineSoft),
          _row(Icons.calendar_today_outlined, 'CLIENTE DESDE',
              dateFull(client.creadoEn)),
          if (client.nota?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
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
                  Text('NOTAS',
                      style: inter(7.5,
                          weight: FontWeight.w700, color: C.red, letterSpacing: 0.7)),
                  const SizedBox(height: 3),
                  Text(client.nota!, style: inter(10.5, color: C.ink2, height: 1.4)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: C.redSoft,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFF1DADB)),
          ),
          child: Icon(icon, size: 14, color: C.red),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: inter(7,
                      weight: FontWeight.w700, color: C.muted, letterSpacing: 0.7)),
              const SizedBox(height: 2),
              Text(value, style: inter(11, color: C.ink2)),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeleteClientCard extends StatelessWidget {
  const _DeleteClientCard({required this.client});
  final Client client;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Eliminar cliente',
              style: inter(11.5, weight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(
            'Solo es posible eliminarlo si no tiene vehículos registrados.',
            style: inter(9.5, color: C.muted, height: 1.4),
          ),
          const SizedBox(height: 9),
          GhostButton(
            label: 'Eliminar',
            icon: Icons.delete_outline_rounded,
            danger: true,
            onTap: () async {
              final ok = await showConfirmDialog(
                context,
                eyebrow: 'CLIENTE',
                title: '¿Eliminar a ${client.nombre}?',
                message:
                    'Solo se puede eliminar un cliente sin vehículos ni órdenes registradas.',
              );
              if (ok && context.mounted) {
                final state = AppScope.of(context);
                final navigator = Navigator.of(context);
                try {
                  await state.deleteClient(client);
                  if (context.mounted) navigator.pop();
                } on AppException catch (e) {
                  if (context.mounted) showAppSnack(context, e.message, error: true);
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
