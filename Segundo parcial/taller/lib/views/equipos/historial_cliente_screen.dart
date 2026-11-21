import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../data/modelos/consultas.dart';
import '../../domain/tipo_equipo.dart';
import '../../viewmodels/equipos_viewmodel.dart';
import '../ordenes/detalle_orden_screen.dart';
import '../widgets/comunes.dart';
import '../widgets/iconos.dart';
import '../widgets/orden_card.dart';
import 'equipo_detalle_screen.dart';

/// Todas las órdenes de un cliente, con sus equipos.
class HistorialClienteScreen extends ConsumerWidget {
  const HistorialClienteScreen({super.key, required this.clienteId});

  final int clienteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historialAsync = ref.watch(historialClienteProvider(clienteId));

    return Scaffold(
      appBar: AppBar(title: const Text('Historial del cliente')),
      body: historialAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => MensajeError(
          mensaje: '$error',
          alReintentar: () =>
              ref.invalidate(historialClienteProvider(clienteId)),
        ),
        data: (historial) {
          if (historial == null) {
            return const MensajeVacio(
              icono: Icons.search_off,
              titulo: 'Cliente no encontrado',
              mensaje: 'El cliente que intentas abrir ya no existe.',
            );
          }
          return _Contenido(historial: historial);
        },
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({required this.historial});

  final HistorialCliente historial;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Tarjeta(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: esquema.primaryContainer,
                    child: Text(
                      historial.cliente.nombre.isEmpty
                          ? '?'
                          : historial.cliente.nombre
                                .trim()
                                .substring(0, 1)
                                .toUpperCase(),
                      style: TextStyle(
                        color: esquema.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          historial.cliente.nombre,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          historial.cliente.telefono,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: esquema.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(),
              ),
              DatoEtiquetado(
                etiqueta: 'Equipos',
                valor: '${historial.equipos.length}',
                icono: Icons.devices_other,
              ),
              DatoEtiquetado(
                etiqueta: 'Órdenes',
                valor: '${historial.ordenes.length}',
                icono: Icons.assignment_outlined,
              ),
              DatoEtiquetado(
                etiqueta: 'Facturado',
                valor: formatearMoneda(historial.totalFacturado),
                icono: Icons.receipt_long_outlined,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SeccionTitulo(
          titulo: 'Equipos del cliente',
          icono: Icons.devices_other,
        ),
        const SizedBox(height: 10),
        for (final equipo in historial.equipos)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Tarjeta(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              onTap: () => abrirEquipoDetalle(context, equipo.id),
              child: Row(
                children: [
                  IconoEquipo(
                    tipo: TipoEquipo.desdeNombre(equipo.tipo),
                    tamano: 38,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${equipo.marca} ${equipo.modelo}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          'Serie ${equipo.numeroSerie}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: esquema.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: esquema.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        SeccionTitulo(
          titulo: 'Órdenes del cliente',
          subtitulo: '${historial.ordenes.length} en total',
          icono: Icons.receipt_long_outlined,
        ),
        const SizedBox(height: 10),
        for (final orden in historial.ordenes)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OrdenCard(
              resumen: orden,
              onTap: () => abrirDetalleOrden(context, orden.orden.id),
            ),
          ),
      ],
    );
  }
}

/// Abre el historial completo de un cliente.
Future<void> abrirHistorialCliente(BuildContext context, int clienteId) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => HistorialClienteScreen(clienteId: clienteId),
    ),
  );
}
