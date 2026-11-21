import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../data/database/app_database.dart';
import '../../theme/colores_semanticos.dart';
import '../../viewmodels/acciones_taller_viewmodel.dart';
import '../../viewmodels/inventario_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/insignias.dart';
import 'formulario_repuesto.dart';

/// Almacén de repuestos: existencias, precios y alertas de stock bajo.
class InventarioScreen extends ConsumerStatefulWidget {
  const InventarioScreen({super.key});

  @override
  ConsumerState<InventarioScreen> createState() => _InventarioScreenState();
}

class _InventarioScreenState extends ConsumerState<InventarioScreen> {
  late final TextEditingController _busqueda;

  @override
  void initState() {
    super.initState();
    _busqueda = TextEditingController(
      text: ref.read(busquedaRepuestosProvider),
    );
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repuestosAsync = ref.watch(repuestosProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _crear(context),
        icon: const Icon(Icons.add),
        label: const Text('Repuesto'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _busqueda,
              onChanged: (valor) => ref
                  .read(busquedaRepuestosProvider.notifier)
                  .actualizar(valor),
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o código',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busqueda.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar',
                        onPressed: () {
                          _busqueda.clear();
                          ref
                              .read(busquedaRepuestosProvider.notifier)
                              .limpiar();
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
          const _BannerStockBajo(),
          Expanded(
            child: repuestosAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => MensajeError(
                mensaje: '$error',
                alReintentar: () => ref.invalidate(repuestosProvider),
              ),
              data: (repuestos) {
                if (repuestos.isEmpty) {
                  return MensajeVacio(
                    icono: Icons.inventory_2_outlined,
                    titulo: _busqueda.text.trim().isEmpty
                        ? 'El almacén está vacío'
                        : 'Sin resultados',
                    mensaje: _busqueda.text.trim().isEmpty
                        ? 'Agrega el primer repuesto para controlar el stock.'
                        : 'Prueba con otro nombre o código.',
                    accion: _busqueda.text.trim().isEmpty
                        ? FilledButton.icon(
                            onPressed: () => _crear(context),
                            icon: const Icon(Icons.add),
                            label: const Text('Agregar repuesto'),
                          )
                        : null,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  itemCount: repuestos.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, indice) {
                    final repuesto = repuestos[indice];
                    return _TarjetaRepuesto(repuesto: repuesto);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _crear(BuildContext context) async {
    final datos = await mostrarFormularioRepuesto(context);
    if (datos == null || !context.mounted) return;

    final error = await ref
        .read(accionesTallerProvider.notifier)
        .guardarRepuesto(
          nombre: datos.nombre,
          codigo: datos.codigo,
          precio: datos.precio,
          existencias: datos.existencias,
          stockMinimo: datos.stockMinimo,
        );
    if (!context.mounted) return;
    _avisar(context, error, 'Repuesto agregado al inventario.');
  }
}

void _avisar(BuildContext context, String? error, String mensajeExito) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(error ?? mensajeExito),
        backgroundColor: error == null
            ? null
            : Theme.of(context).colorScheme.error,
      ),
    );
}

class _BannerStockBajo extends ConsumerWidget {
  const _BannerStockBajo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final porAgotarse =
        ref.watch(repuestosPorAgotarseProvider).value ?? const <Repuesto>[];
    if (porAgotarse.isEmpty) return const SizedBox.shrink();

    final esquema = Theme.of(context).colorScheme;
    final (fondoAviso, textoAviso) = ColoresSemanticos.ambar(context);
    final nombres = porAgotarse.take(3).map((r) => r.nombre).join(', ');

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: fondoAviso,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: textoAviso.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: textoAviso, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${porAgotarse.length} repuesto(s) por agotarse: $nombres',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: textoAviso,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(
            Icons.inventory_2_outlined,
            size: 18,
            color: esquema.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _TarjetaRepuesto extends ConsumerWidget {
  const _TarjetaRepuesto({required this.repuesto});

  final Repuesto repuesto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final esquema = Theme.of(context).colorScheme;

    return Tarjeta(
      padding: const EdgeInsets.all(14),
      onTap: () => _editar(context, ref),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: esquema.primaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.memory, color: esquema.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  repuesto.nombre,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${repuesto.codigo} · ${formatearMoneda(repuesto.precio)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: esquema.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    StockBadge(
                      existencias: repuesto.existencias,
                      stockMinimo: repuesto.stockMinimo,
                    ),
                    const Spacer(),
                    _BotonCantidad(
                      icono: Icons.remove,
                      tooltip: 'Quitar una unidad',
                      alPulsar: () => _ajustar(context, ref, -1),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        '${repuesto.existencias}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    _BotonCantidad(
                      icono: Icons.add,
                      tooltip: 'Agregar una unidad',
                      alPulsar: () => _ajustar(context, ref, 1),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editar(BuildContext context, WidgetRef ref) async {
    final datos = await mostrarFormularioRepuesto(
      context,
      repuesto: repuesto,
    );
    if (datos == null || !context.mounted) return;

    final error = await ref
        .read(accionesTallerProvider.notifier)
        .guardarRepuesto(
          id: repuesto.id,
          nombre: datos.nombre,
          codigo: datos.codigo,
          precio: datos.precio,
          existencias: datos.existencias,
          stockMinimo: datos.stockMinimo,
        );
    if (!context.mounted) return;
    _avisar(context, error, 'Repuesto actualizado.');
  }

  Future<void> _ajustar(
    BuildContext context,
    WidgetRef ref,
    int delta,
  ) async {
    final error = await ref
        .read(accionesTallerProvider.notifier)
        .ajustarExistencias(repuestoId: repuesto.id, delta: delta);
    if (!context.mounted) return;
    _avisar(context, error, 'Existencias actualizadas.');
  }
}

class _BotonCantidad extends StatelessWidget {
  const _BotonCantidad({
    required this.icono,
    required this.tooltip,
    required this.alPulsar,
  });

  final IconData icono;
  final String tooltip;
  final VoidCallback alPulsar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton(
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        tooltip: tooltip,
        onPressed: alPulsar,
        icon: Icon(icono, size: 18),
      ),
    );
  }
}
