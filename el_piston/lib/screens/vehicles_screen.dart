import 'package:flutter/material.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/form_dialogs.dart';
import '../widgets/order_dialogs.dart';
import '../widgets/ui.dart';
import 'vehicle_detail_screen.dart';

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({super.key});

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  final _search = TextEditingController();
  String _query = '';
  bool _onlyOpen = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final q = _query.trim().toLowerCase();
    final filtered = state.vehicles.where((v) {
      if (_onlyOpen && state.openCountOfVehicle(v.id) == 0) return false;
      if (q.isEmpty) return true;
      final client = state.client(v.clienteId)?.nombre ?? '';
      return '${v.placa} ${v.marca} ${v.modelo} $client'.toLowerCase().contains(q);
    }).toList();
    final inShop =
        state.vehicles.where((v) => state.openCountOfVehicle(v.id) > 0).length;
    final withFleet = state.clients
        .where((c) => state.vehiclesOfClient(c.id).length > 1)
        .length;

    return PageScaffold(
      current: 'vehiculos',
      pageName: 'Vehículos',
      onNewOrder: () => showNewOrderDialog(context),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 24, 12, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FLOTA DE CLIENTES',
                style: inter(9.5, weight: FontWeight.w700, color: C.red, letterSpacing: 1.4)),
            const SizedBox(height: 5),
            Text('Vehículos',
                style: barlow(33, weight: FontWeight.w800, height: 0.98)),
            const SizedBox(height: 7),
            Text('Matrícula, kilometraje e historial de servicios de cada vehículo.',
                style: inter(12.5, color: C.muted, height: 1.45)),
            const SizedBox(height: 15),
            RedButton(
              label: 'Nuevo vehículo',
              icon: Icons.add_rounded,
              onTap: () async {
                final created = await showVehicleDialog(context);
                if (created != null && mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => VehicleDetailScreen(vehicleId: created.id)),
                  );
                }
              },
            ),
            const SizedBox(height: 14),
            StatCard(
              label: 'Vehículos registrados',
              value: '${state.vehicles.length}',
              sub: '${state.vehicles.map((v) => v.marca).toSet().length} marcas distintas',
            ),
            StatCard(
              label: 'Actualmente en taller',
              value: '$inShop',
              sub: 'Con al menos una orden abierta',
            ),
            StatCard(
              label: 'Clientes con flota',
              value: '$withFleet',
              sub: 'Más de un vehículo',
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
                            hint: 'Buscar por matrícula, marca, modelo o cliente…',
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
                                  value: _onlyOpen,
                                  onChanged: (v) => setState(() => _onlyOpen = v ?? false),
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
                              Text('Solo con orden abierta',
                                  style: inter(10.5, color: C.ink2)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _VehicleTable(vehicles: filtered, state: state),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: C.lineSoft)),
                      ),
                      child: Text(
                        'Mostrando ${filtered.length} de ${state.vehicles.length} vehículos',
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

class _VehicleTable extends StatelessWidget {
  const _VehicleTable({required this.vehicles, required this.state});
  final List<Vehicle> vehicles;
  final AppState state;

  static const _widths = [108.0, 172.0, 150.0];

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
                  bottom: BorderSide(color: C.line),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _header('MATRÍCULA', _widths[0]),
                  _header('VEHÍCULO', _widths[1]),
                  _header('CLIENTE', _widths[2]),
                ],
              ),
            ),
            if (vehicles.isEmpty)
              Padding(
                padding: const EdgeInsets.all(26),
                child: Text('No hay vehículos que coincidan.',
                    style: inter(11.5, color: C.muted)),
              ),
            for (final vehicle in vehicles)
              InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => VehicleDetailScreen(vehicleId: vehicle.id)),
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
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: PlateChip(placa: vehicle.placa),
                        ),
                      ),
                      SizedBox(
                        width: _widths[1],
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(vehicle.descripcion,
                                style: inter(11.5,
                                    weight: FontWeight.w600, height: 1.1)),
                            const SizedBox(height: 3),
                            Text('${vehicle.anio} · ${km(vehicle.km)} km',
                                style: inter(9, color: C.muted)),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: _widths[2],
                        child: Text(
                          state.client(vehicle.clienteId)?.nombre ?? '—',
                          overflow: TextOverflow.ellipsis,
                          style: inter(10.5, color: C.ink2),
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
