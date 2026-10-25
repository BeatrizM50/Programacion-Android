import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/datos_iniciales.dart';
import '../views/agenda/agenda_screen.dart';
import '../views/clientes/clientes_screen.dart';
import '../views/detalle_turno/detalle_turno_screen.dart';
import '../views/estilistas/estilistas_screen.dart';
import '../views/formulario_turno/formulario_turno_screen.dart';
import '../views/servicios/servicios_screen.dart';
import '../widgets/mensaje_vacio.dart';
import 'home_shell.dart';

final GlobalKey<NavigatorState> _navegadorRaiz = GlobalKey<NavigatorState>(
  debugLabel: 'raiz',
);

/// Configuración de rutas de la aplicación.
///
/// Las cuatro pestañas viven en un [StatefulShellRoute.indexedStack] y las
/// pantallas de Detalle y Formulario se abren por encima de la barra inferior.
GoRouter crearRouter() {
  return GoRouter(
    navigatorKey: _navegadorRaiz,
    initialLocation: '/agenda',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/agenda',
                builder: (context, state) => AgendaScreen(
                  estilistaId: state.uri.queryParameters['estilista'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/clientes',
                builder: (context, state) => const ClientesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/servicios',
                builder: (context, state) => const ServiciosScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/estilistas',
                builder: (context, state) => const EstilistasScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/turno/nuevo',
        parentNavigatorKey: _navegadorRaiz,
        builder: (context, state) => FormularioTurnoScreen(
          iniciales: state.extra is DatosInicialesTurno
              ? state.extra as DatosInicialesTurno
              : null,
        ),
      ),
      GoRoute(
        path: '/turno/:id',
        parentNavigatorKey: _navegadorRaiz,
        builder: (context, state) =>
            DetalleTurnoScreen(turnoId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'editar',
            parentNavigatorKey: _navegadorRaiz,
            builder: (context, state) =>
                FormularioTurnoScreen(turnoId: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => _RutaNoEncontrada(
      ubicacion: state.uri.toString(),
    ),
  );
}

class _RutaNoEncontrada extends StatelessWidget {
  const _RutaNoEncontrada({required this.ubicacion});

  final String ubicacion;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Expanded(
              child: MensajeVacio(
                icono: Icons.explore_off_outlined,
                titulo: 'Página no encontrada',
                descripcion:
                    'La ruta solicitada no existe. Vuelve a la agenda para continuar.',
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => context.go('/agenda'),
                  child: const Text('Ir a la agenda'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
