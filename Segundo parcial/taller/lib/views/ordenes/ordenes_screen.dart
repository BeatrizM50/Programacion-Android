import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/estado_orden.dart';
import '../../viewmodels/ordenes_viewmodel.dart';
import '../../viewmodels/tema_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/orden_card.dart';
import 'detalle_orden_screen.dart';
import 'nueva_orden_screen.dart';

/// Pantalla principal: órdenes del taller con filtro por estado.
class OrdenesScreen extends ConsumerWidget {
  const OrdenesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conteos =
        ref.watch(conteosOrdenesProvider).value ??
        const <EstadoOrden, int>{};
    final total = conteos.values.fold<int>(0, (suma, valor) => suma + valor);
    final abiertas = conteos.entries
        .where((entrada) => entrada.key.estaAbierta)
        .fold<int>(0, (suma, entrada) => suma + entrada.value);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Taller',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              'Gestión de reparaciones',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: Theme.of(context).brightness == Brightness.dark
                ? 'Cambiar a modo claro'
                : 'Cambiar a modo oscuro',
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () => ref
                .read(temaProvider.notifier)
                .alternar(Theme.of(context).brightness),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$abiertas abiertas',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirNuevaOrden(context),
        icon: const Icon(Icons.add),
        label: const Text('Nueva orden'),
      ),
      body: Column(
        children: [
          _FiltrosEstado(conteos: conteos, total: total),
          Expanded(child: _ListaOrdenes()),
        ],
      ),
    );
  }
}

class _FiltrosEstado extends ConsumerWidget {
  const _FiltrosEstado({required this.conteos, required this.total});

  final Map<EstadoOrden, int> conteos;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtro = ref.watch(filtroOrdenesProvider);

    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _chip(ref, filtro, null, 'Todas', total),
          for (final estado in EstadoOrden.values)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _chip(
                ref,
                filtro,
                estado,
                estado.etiqueta,
                conteos[estado] ?? 0,
              ),
            ),
        ],
      ),
    );
  }

  Widget _chip(
    WidgetRef ref,
    EstadoOrden? filtro,
    EstadoOrden? estado,
    String etiqueta,
    int cantidad,
  ) {
    final seleccionado = filtro == estado;
    return ChoiceChip(
      selected: seleccionado,
      showCheckmark: false,
      label: Text('$etiqueta · $cantidad'),
      onSelected: (_) =>
          ref.read(filtroOrdenesProvider.notifier).seleccionar(estado),
    );
  }
}

class _ListaOrdenes extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordenesAsync = ref.watch(ordenesProvider);
    final filtro = ref.watch(filtroOrdenesProvider);

    return ordenesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => MensajeError(
        mensaje: '$error',
        alReintentar: () => ref.invalidate(ordenesProvider),
      ),
      data: (ordenes) {
        if (ordenes.isEmpty) {
          return MensajeVacio(
            icono: Icons.inbox_outlined,
            titulo: filtro == null
                ? 'Todavía no hay órdenes'
                : 'Sin órdenes en "${filtro.etiqueta}"',
            mensaje: filtro == null
                ? 'Registra la llegada de un equipo para comenzar.'
                : 'Prueba con otro filtro o registra una nueva visita.',
            accion: filtro == null
                ? FilledButton.icon(
                    onPressed: () => abrirNuevaOrden(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Registrar la primera orden'),
                  )
                : null,
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(ordenesProvider);
            ref.invalidate(conteosOrdenesProvider);
          },
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: ordenes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, indice) {
              final resumen = ordenes[indice];
              return OrdenCard(
                resumen: resumen,
                onTap: () => abrirDetalleOrden(context, resumen.orden.id),
              );
            },
          ),
        );
      },
    );
  }
}
