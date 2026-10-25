import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Contenedor de las cuatro pestañas con la barra de navegación inferior.
///
/// [StatefulShellRoute.indexedStack] mantiene el estado y el scroll de cada
/// pestaña al cambiar de destino.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (indice) => navigationShell.goBranch(
          indice,
          initialLocation: indice == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Agenda',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Clientes',
          ),
          NavigationDestination(
            icon: Icon(Icons.content_cut),
            selectedIcon: Icon(Icons.content_cut),
            label: 'Servicios',
          ),
          NavigationDestination(
            icon: Icon(Icons.perm_contact_calendar_outlined),
            selectedIcon: Icon(Icons.perm_contact_calendar),
            label: 'Estilistas',
          ),
        ],
      ),
    );
  }
}
