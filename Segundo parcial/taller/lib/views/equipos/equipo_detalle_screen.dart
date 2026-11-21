import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../data/modelos/consultas.dart';
import '../../domain/tipo_equipo.dart';
import '../../viewmodels/equipos_viewmodel.dart';
import '../ordenes/detalle_orden_screen.dart';
import '../ordenes/nueva_orden_screen.dart';
import '../widgets/comunes.dart';
import '../widgets/iconos.dart';
import '../widgets/orden_card.dart';
import 'historial_cliente_screen.dart';
/// Historial de un equipo: datos fijos y todas sus visitas al taller.
class EquipoDetalleScreen extends ConsumerWidget {
  const EquipoDetalleScreen({super.key, required this.equipoId});

  final int equipoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detalleAsync = ref.watch(equipoDetalleProvider(equipoId));

    return Scaffold(
      appBar: AppBar(title: const Text('Equipo')),
      body: detalleAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => MensajeError(
          mensaje: '$error',
          alReintentar: () => ref.invalidate(equipoDetalleProvider(equipoId)),
        ),
        data: (detalle) {
          if (detalle == null) {
            return const MensajeVacio(
              icono: Icons.search_off,
              titulo: 'Equipo no encontrado',
              mensaje: 'El equipo que intentas abrir ya no existe.',
            );
          }
          return _Contenido(detalle: detalle);
        },
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({required this.detalle});

  final EquipoDetalle detalle;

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
                  IconoEquipo(
                    tipo: TipoEquipo.desdeNombre(detalle.equipo.tipo),
                    tamano: 48,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${detalle.equipo.marca} ${detalle.equipo.modelo}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${TipoEquipo.desdeNombre(detalle.equipo.tipo).etiqueta} · '
                          'Serie ${detalle.equipo.numeroSerie}',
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
                etiqueta: 'Dueño',
                valor: detalle.cliente.nombre,
                icono: Icons.person_outline,
              ),
              DatoEtiquetado(
                etiqueta: 'Teléfono',
                valor: detalle.cliente.telefono,
                icono: Icons.phone_outlined,
              ),
              DatoEtiquetado(
                etiqueta: 'Visitas',
                valor: '${detalle.ordenes.length}',
                icono: Icons.history,
              ),
              DatoEtiquetado(
                etiqueta: 'Facturado',
                valor: formatearMoneda(detalle.totalFacturado),
                icono: Icons.receipt_long_outlined,
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => abrirHistorialCliente(
                  context,
                  detalle.cliente.id,
                ),
                icon: const Icon(Icons.folder_shared_outlined),
                label: const Text('Historial del cliente'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => abrirNuevaOrden(
                  context,
                  equipoIdInicial: detalle.equipo.id,
                  descripcionEquipoInicial:
                      '${detalle.equipo.marca} ${detalle.equipo.modelo} · '
                      '${detalle.cliente.nombre}',
                ),
                icon: const Icon(Icons.add),
                label: const Text('Nueva visita'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SeccionTitulo(
          titulo: 'Historial de reparaciones',
          subtitulo: detalle.ordenes.isEmpty
              ? 'Sin visitas registradas'
              : '${detalle.ordenes.length} visita(s)',
          icono: Icons.build_outlined,
        ),
        const SizedBox(height: 10),
        if (detalle.ordenes.isEmpty)
          Text(
            'Este equipo todavía no tiene órdenes registradas.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: esquema.onSurfaceVariant,
            ),
          )
        else
          for (final orden in detalle.ordenes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OrdenCard(
                resumen: orden,
                mostrarEquipo: false,
                onTap: () => abrirDetalleOrden(context, orden.orden.id),
              ),
            ),
      ],
    );
  }
}

/// Abre el historial de un equipo.
Future<void> abrirEquipoDetalle(BuildContext context, int equipoId) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => EquipoDetalleScreen(equipoId: equipoId),
    ),
  );
}
