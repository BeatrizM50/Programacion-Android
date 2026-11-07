import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/dialog_base.dart';
import '../widgets/form_dialogs.dart';
import '../widgets/order_dialogs.dart';
import '../widgets/ui.dart';
import 'client_detail_screen.dart';
import 'order_detail_screen.dart';

class VehicleDetailScreen extends StatelessWidget {
  const VehicleDetailScreen({super.key, required this.vehicleId});
  final int vehicleId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final vehicle = state.vehicle(vehicleId);
    if (vehicle == null) {
      return PageScaffold(
        current: 'vehiculos',
        pageName: 'Detalle de vehículo',
        child: Center(
          child: Text('Este vehículo ya no existe.', style: inter(13, color: C.muted)),
        ),
      );
    }
    final client = state.client(vehicle.clienteId);
    final orders = state.ordersOfVehicle(vehicle.id);
    final open = state.openCountOfVehicle(vehicle.id);
    final total = state.totalBilledOfVehicle(vehicle.id);
    final balance = state.balanceOfVehicle(vehicle.id);
    final last = orders.isEmpty ? null : orders.first;

    return PageScaffold(
      current: 'vehiculos',
      pageName: 'Detalle de vehículo',
      onNewOrder: () async {
        final created = await showNewOrderDialog(
          context,
          presetClientId: client?.id,
          presetVehicleId: vehicle.id,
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
                    Text('Vehículos',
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
                await showVehicleDialog(context, vehicle: vehicle);
              },
            ),
            const SizedBox(height: 8),
            RedButton(
              label: 'Nueva orden',
              icon: Icons.add_rounded,
              onTap: () async {
                final created = await showNewOrderDialog(
                  context,
                  presetClientId: client?.id,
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
            const SizedBox(height: 15),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: C.ink,
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: const [
                      BoxShadow(color: Color(0x22000000), blurRadius: 10, offset: Offset(0, 5)),
                    ],
                  ),
                  child: const Icon(Icons.directions_car_rounded,
                      size: 25, color: Colors.white),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('VEHÍCULO · ${vehicle.anio}',
                          style: inter(8,
                              weight: FontWeight.w700, color: C.red, letterSpacing: 1)),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Flexible(
                            child: Text(vehicle.descripcion,
                                overflow: TextOverflow.ellipsis,
                                style: barlow(27, weight: FontWeight.w800, height: 1)),
                          ),
                          const SizedBox(width: 7),
                          PlateChip(placa: vehicle.placa),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${client?.nombre ?? ''} · ${client?.telefono ?? ''} · ${km(vehicle.km)} km',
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: C.ink,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text('$open orden(es) abierta(s)',
                      style: inter(8.5,
                          weight: FontWeight.w600, color: Colors.white)),
                ),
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
              label: 'Visitas al taller',
              value: '${orders.length}',
              sub: '$open actualmente abiertas',
            ),
            StatCard(
              label: 'Total facturado',
              value: money(total),
              sub: 'En todo el historial',
            ),
            StatCard(
              label: 'Saldo pendiente',
              value: money(balance),
              sub: balance > 0 ? 'Requiere seguimiento' : 'Sin saldo pendiente',
              valueColor: balance > 0 ? C.red : C.ink,
            ),
            StatCard(
              label: 'Última visita',
              value: last == null ? '—' : relativeDay(last.fechaIngreso, state.now),
              sub: last?.folio ?? 'Sin visitas registradas',
            ),
            const SizedBox(height: 4),
            _HistoryCard(orders: orders),
            _NotesCard(vehicle: vehicle),
            _OwnerCard(vehicle: vehicle, client: client),
            _DeleteVehicleCard(vehicle: vehicle),
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.orders});
  final List<ServiceOrder> orders;

  static const _widths = [135.0, 70.0, 100.0];

  @override
  Widget build(BuildContext context) {
    return AppCard(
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
                child: Text('Órdenes de servicio',
                    style: barlow(18, weight: FontWeight.w800, height: 1.05)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: C.surface3,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text('${orders.length} registros',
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
                    child: Row(
                      children: [
                        _header('ORDEN', _widths[0]),
                        _header('ENTRADA', _widths[1]),
                        _header('ESTADO', _widths[2]),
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
                        height: 48,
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
                                  Text(
                                    order.problema ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: inter(8, color: C.muted),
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
                                  Text(dateShortPlain(order.fechaIngreso),
                                      style: inter(9)),
                                  Text('${order.fechaIngreso.year}',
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

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.vehicle});
  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('OBSERVACIONES',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 3),
          Text('Notas del vehículo',
              style: barlow(18, weight: FontWeight.w800, height: 1.05)),
          const SizedBox(height: 11),
          Text(
            vehicle.nota?.isNotEmpty == true
                ? vehicle.nota!
                : 'Sin notas registradas para este vehículo.',
            style: inter(10.5, color: vehicle.nota?.isNotEmpty == true ? C.ink2 : C.muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _OwnerCard extends StatelessWidget {
  const _OwnerCard({required this.vehicle, required this.client});
  final Vehicle vehicle;
  final Client? client;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PROPIETARIO',
              style: inter(8.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.3)),
          const SizedBox(height: 3),
          Text('Cliente',
              style: barlow(18, weight: FontWeight.w800, height: 1.05)),
          const SizedBox(height: 10),
          InkWell(
            onTap: client == null
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => ClientDetailScreen(clientId: client!.id)),
                    ),
            borderRadius: BorderRadius.circular(9),
            child: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: C.surface2,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: C.line),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: C.redSoft,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: const Color(0xFFF1D8D9)),
                    ),
                    child: const Icon(Icons.person_outline_rounded,
                        size: 18, color: C.red),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(client?.nombre ?? '—',
                            style: inter(11.5, weight: FontWeight.w700, height: 1.1)),
                        const SizedBox(height: 2),
                        Text(client?.telefono ?? '', style: inter(9, color: C.muted)),
                        if (client?.email != null)
                          Text(client!.email!, style: inter(9, color: C.muted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 17, color: C.muted2),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          _kv('Matrícula', vehicle.placa),
          const Divider(height: 13, color: C.lineSoft),
          _kv('Marca / modelo', vehicle.descripcion),
          const Divider(height: 13, color: C.lineSoft),
          _kv('Año', '${vehicle.anio}'),
          const Divider(height: 13, color: C.lineSoft),
          _kv('Kilometraje', '${km(vehicle.km)} km'),
        ],
      ),
    );
  }

  Widget _kv(String label, String value) {
    return Row(
      children: [
        Expanded(child: Text(label, style: inter(9.5, color: C.muted))),
        Text(value, style: inter(9.5, weight: FontWeight.w600)),
      ],
    );
  }
}

class _DeleteVehicleCard extends StatelessWidget {
  const _DeleteVehicleCard({required this.vehicle});
  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
      color: C.redSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Eliminar vehículo',
              style: inter(11.5, weight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(
            'Solo es posible eliminarlo si no tiene órdenes de servicio.',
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
                eyebrow: 'VEHÍCULO',
                title: '¿Eliminar ${vehicle.placa}?',
                message:
                    'Solo se puede eliminar un vehículo sin órdenes de servicio registradas.',
              );
              if (ok && context.mounted) {
                final state = AppScope.of(context);
                final navigator = Navigator.of(context);
                try {
                  await state.deleteVehicle(vehicle);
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
