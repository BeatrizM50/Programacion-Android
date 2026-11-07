import 'package:flutter/material.dart';

import 'clients_screen.dart';
import 'inventory_screen.dart';
import 'mechanics_screen.dart';
import 'orders_screen.dart';
import 'panel_screen.dart';
import 'reports_screen.dart';
import 'vehicles_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, this.initialTab = 'panel'});

  final String initialTab;

  @override
  Widget build(BuildContext context) {
    switch (initialTab) {
      case 'ordenes':
        return const OrdersScreen();
      case 'clientes':
        return const ClientsScreen();
      case 'vehiculos':
        return const VehiclesScreen();
      case 'inventario':
        return const InventoryScreen();
      case 'mecanicos':
        return const MechanicsScreen();
      case 'reportes':
        return const ReportsScreen();
      case 'panel':
      default:
        return const PanelScreen();
    }
  }
}
