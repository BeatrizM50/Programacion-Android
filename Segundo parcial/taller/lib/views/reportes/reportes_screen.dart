import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../data/modelos/consultas.dart';
import '../../domain/estado_orden.dart';
import '../../theme/colores_semanticos.dart';
import '../../viewmodels/reportes_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/insignias.dart';
import 'tecnicos_screen.dart';

/// Reportes del taller: órdenes abiertas, carga por técnico y stock bajo.
class ReportesScreen extends ConsumerWidget {
  const ReportesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumenAsync = ref.watch(resumenReportesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        actions: [
          IconButton(
            tooltip: 'Técnicos',
            onPressed: () => abrirTecnicos(context),
            icon: const Icon(Icons.groups_outlined),
          ),
        ],
      ),
      body: resumenAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => MensajeError(
          mensaje: '$error',
          alReintentar: () => ref.invalidate(resumenReportesProvider),
        ),
        data: (resumen) => _Contenido(resumen: resumen),
      ),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido({required this.resumen});

  final ResumenReportes resumen;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final maxCarga = resumen.cargaPorTecnico.fold<int>(
      1,
      (maximo, carga) =>
          carga.ordenesAbiertas > maximo ? carga.ordenesAbiertas : maximo,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final ancho = (constraints.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: ancho,
                  child: _TarjetaMetrica(
                    titulo: 'Órdenes abiertas',
                    valor: '${resumen.totalAbiertas}',
                    icono: Icons.assignment_outlined,
                    color: esquema.primary,
                  ),
                ),
                SizedBox(
                  width: ancho,
                  child: _TarjetaMetrica(
                    titulo: 'En reparación',
                    valor:
                        '${resumen.ordenesPorEstado[EstadoOrden.enReparacion] ?? 0}',
                    icono: Icons.build_circle_outlined,
                    color: ColoresSemanticos.azulTexto(context),
                  ),
                ),
                SizedBox(
                  width: ancho,
                  child: _TarjetaMetrica(
                    titulo: 'Listas para entregar',
                    valor:
                        '${resumen.ordenesPorEstado[EstadoOrden.lista] ?? 0}',
                    icono: Icons.check_circle_outline,
                    color: ColoresSemanticos.verdeTexto(context),
                  ),
                ),
                SizedBox(
                  width: ancho,
                  child: _TarjetaMetrica(
                    titulo: 'Sin técnico asignado',
                    valor: '${resumen.ordenesSinAsignar}',
                    icono: Icons.person_search_outlined,
                    color: ColoresSemanticos.ambarTexto(context),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        const SeccionTitulo(
          titulo: 'Carga por técnico',
          subtitulo: 'Órdenes abiertas asignadas a cada responsable',
          icono: Icons.engineering_outlined,
        ),
        const SizedBox(height: 10),
        if (resumen.cargaPorTecnico.isEmpty)
          Text(
            'No hay técnicos activos.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: esquema.onSurfaceVariant,
            ),
          )
        else
          for (final carga in resumen.cargaPorTecnico)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Tarjeta(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: esquema.primaryContainer,
                          child: Text(
                            carga.tecnico.nombre.isEmpty
                                ? '?'
                                : carga.tecnico.nombre
                                      .trim()
                                      .substring(0, 1)
                                      .toUpperCase(),
                            style: TextStyle(
                              color: esquema.onPrimaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                carga.tecnico.nombre,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${carga.ordenesAbiertas} orden(es) abiertas',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: esquema.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              formatearMoneda(carga.totalPendiente),
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: esquema.primary,
                                  ),
                            ),
                            Text(
                              'pendiente',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: esquema.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        minHeight: 6,
                        value: maxCarga == 0
                            ? 0
                            : carga.ordenesAbiertas / maxCarga,
                        backgroundColor: esquema.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 12),
        SeccionTitulo(
          titulo: 'Repuestos por agotarse',
          subtitulo: resumen.repuestosPorAgotarse.isEmpty
              ? 'Todo el inventario está sobre el mínimo'
              : '${resumen.repuestosPorAgotarse.length} requieren reposición',
          icono: Icons.warning_amber_rounded,
        ),
        const SizedBox(height: 10),
        if (resumen.repuestosPorAgotarse.isEmpty)
          Tarjeta(
            child: Row(
              children: [
                Icon(Icons.check_circle_outline, color: esquema.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No hay repuestos por debajo del stock mínimo.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          )
        else
          for (final repuesto in resumen.repuestosPorAgotarse)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Tarjeta(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            repuesto.nombre,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${repuesto.codigo} · '
                            'mínimo ${repuesto.stockMinimo}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: esquema.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    StockBadge(
                      existencias: repuesto.existencias,
                      stockMinimo: repuesto.stockMinimo,
                    ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 18),
        Tarjeta(
          color: esquema.primaryContainer.withValues(alpha: 0.35),
          child: Row(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                color: esquema.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Valor del inventario',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Existencias × precio unitario',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: esquema.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                formatearMoneda(resumen.valorInventario),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: esquema.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => abrirTecnicos(context),
          icon: const Icon(Icons.groups_outlined),
          label: const Text('Gestionar técnicos'),
        ),
      ],
    );
  }
}

class _TarjetaMetrica extends StatelessWidget {
  const _TarjetaMetrica({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
  });

  final String titulo;
  final String valor;
  final IconData icono;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tarjeta(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: color, size: 22),
          const SizedBox(height: 10),
          Text(
            valor,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            titulo,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
