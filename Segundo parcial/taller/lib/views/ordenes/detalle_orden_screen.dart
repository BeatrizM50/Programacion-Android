import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../data/database/app_database.dart';
import '../../data/modelos/consultas.dart';
import '../../domain/estado_orden.dart';
import '../../domain/tipo_equipo.dart';
import '../../viewmodels/acciones_taller_viewmodel.dart';
import '../../viewmodels/detalle_orden_viewmodel.dart';
import '../equipos/equipo_detalle_screen.dart';
import '../widgets/comunes.dart';
import '../widgets/iconos.dart';
import '../widgets/insignias.dart';
import 'dialogos_orden.dart';

/// Detalle de una orden: datos, acciones según el estado, trabajos, repuestos
/// y total.
class DetalleOrdenScreen extends ConsumerWidget {
  const DetalleOrdenScreen({super.key, required this.ordenId});

  final int ordenId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detalleAsync = ref.watch(detalleOrdenProvider(ordenId));

    return Scaffold(
      appBar: AppBar(title: Text('Orden #$ordenId')),
      body: detalleAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => MensajeError(
          mensaje: '$error',
          alReintentar: () => ref.invalidate(detalleOrdenProvider(ordenId)),
        ),
        data: (detalle) {
          if (detalle == null) {
            return const MensajeVacio(
              icono: Icons.search_off,
              titulo: 'Orden no encontrada',
              mensaje: 'La orden que intentas abrir ya no existe.',
            );
          }
          return _Contenido(detalle: detalle);
        },
      ),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.detalle});

  final DetalleOrden detalle;

  bool get _editable => detalle.resumen.estado.estaAbierta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _TarjetaResumen(detalle: detalle),
        const SizedBox(height: 12),
        _TarjetaEstado(detalle: detalle),
        const SizedBox(height: 12),
        _SeccionTrabajos(detalle: detalle, editable: _editable),
        const SizedBox(height: 12),
        _SeccionRepuestos(detalle: detalle, editable: _editable),
        const SizedBox(height: 12),
        _TarjetaTotales(detalle: detalle),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => abrirEquipoDetalle(
            context,
            detalle.resumen.equipo.id,
          ),
          icon: const Icon(Icons.history),
          label: const Text('Ver historial del equipo'),
        ),
      ],
    );
  }
}

class _TarjetaResumen extends ConsumerWidget {
  const _TarjetaResumen({required this.detalle});

  final DetalleOrden detalle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final esquema = Theme.of(context).colorScheme;
    final resumen = detalle.resumen;
    final orden = resumen.orden;

    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconoEquipo(
                tipo: TipoEquipo.desdeNombre(resumen.equipo.tipo),
                tamano: 48,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resumen.descripcionEquipo,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${TipoEquipo.desdeNombre(resumen.equipo.tipo).etiqueta} · '
                      'Serie ${resumen.equipo.numeroSerie}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: esquema.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              EstadoBadge(estado: resumen.estado),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(),
          ),
          DatoEtiquetado(
            etiqueta: 'Cliente',
            valor: resumen.cliente.nombre,
            icono: Icons.person_outline,
          ),
          DatoEtiquetado(
            etiqueta: 'Teléfono',
            valor: resumen.cliente.telefono,
            icono: Icons.phone_outlined,
          ),
          DatoEtiquetado(
            etiqueta: 'Recibida',
            valor: formatearFechaHora(orden.fechaRecepcion),
            icono: Icons.event_outlined,
          ),
          DatoEtiquetado(
            etiqueta: 'Técnico',
            valor: resumen.tecnico?.nombre ?? 'Sin asignar',
            icono: Icons.engineering_outlined,
          ),
          if (orden.fechaEntrega != null)
            DatoEtiquetado(
              etiqueta: 'Entregada',
              valor: formatearFechaHora(orden.fechaEntrega!),
              icono: Icons.done_all,
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(),
          ),
          _TextoConEtiqueta(
            etiqueta: 'Falla reportada',
            valor: orden.fallaReportada,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _TextoConEtiqueta(
                  etiqueta: 'Diagnóstico',
                  valor: (orden.diagnostico == null ||
                          orden.diagnostico!.trim().isEmpty)
                      ? 'Sin diagnóstico registrado'
                      : orden.diagnostico!,
                  atenuado:
                      orden.diagnostico == null ||
                      orden.diagnostico!.trim().isEmpty,
                ),
              ),
              if (detalle.resumen.estado.estaAbierta)
                IconButton(
                  tooltip: 'Editar diagnóstico',
                  onPressed: () async {
                    final nuevo = await mostrarDialogoDiagnostico(
                      context,
                      orden.diagnostico,
                    );
                    if (nuevo == null || !context.mounted) return;
                    final error = await ref
                        .read(accionesTallerProvider.notifier)
                        .actualizarDiagnostico(
                          ordenId: orden.id,
                          diagnostico: nuevo,
                        );
                    if (!context.mounted) return;
                    _mostrarResultado(
                      context,
                      error,
                      'Diagnóstico actualizado.',
                    );
                  },
                  icon: const Icon(Icons.edit_outlined, size: 20),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TextoConEtiqueta extends StatelessWidget {
  const _TextoConEtiqueta({
    required this.etiqueta,
    required this.valor,
    this.atenuado = false,
  });

  final String etiqueta;
  final String valor;
  final bool atenuado;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          etiqueta,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: esquema.onSurfaceVariant),
        ),
        const SizedBox(height: 3),
        Text(
          valor,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: atenuado ? esquema.onSurfaceVariant : esquema.onSurface,
          ),
        ),
      ],
    );
  }
}

class _TarjetaEstado extends ConsumerWidget {
  const _TarjetaEstado({required this.detalle});

  final DetalleOrden detalle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = detalle.resumen.estado;
    final esquema = Theme.of(context).colorScheme;
    final principales = switch (estado) {
      EstadoOrden.recibida => [
        FilledButton.icon(
          onPressed: () => _tomarOrden(context, ref),
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('Tomar orden'),
        ),
      ],
      EstadoOrden.enReparacion => [
        FilledButton.icon(
          onPressed: () => _cambiarEstado(
            context,
            ref,
            EstadoOrden.lista,
          ),
          icon: const Icon(Icons.check_circle_outline),
          label: const Text('Marcar como lista'),
        ),
      ],
      EstadoOrden.lista => [
        FilledButton.icon(
          onPressed: () => _cambiarEstado(
            context,
            ref,
            EstadoOrden.entregada,
          ),
          icon: const Icon(Icons.done_all),
          label: const Text('Marcar como entregada'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _cambiarEstado(
            context,
            ref,
            EstadoOrden.enReparacion,
          ),
          icon: const Icon(Icons.replay),
          label: const Text('Reabrir reparación'),
        ),
      ],
      EstadoOrden.entregada || EstadoOrden.cancelada => const <Widget>[],
    };

    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SeccionTitulo(
            titulo: 'Acciones de la orden',
            icono: Icons.play_circle_outline,
          ),
          const SizedBox(height: 12),
          if (principales.isEmpty)
            Text(
              estado == EstadoOrden.entregada
                  ? 'Orden entregada. Solo queda disponible para consulta.'
                  : 'Orden cancelada. Solo queda disponible para consulta.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: esquema.onSurfaceVariant,
              ),
            )
          else
            ...principales,
          if (detalle.resumen.estado.estaAbierta) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: esquema.error),
              onPressed: () =>
                  _cambiarEstado(context, ref, EstadoOrden.cancelada),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancelar orden'),
            ),
          ],
          if (estado == EstadoOrden.recibida) ...[
            const SizedBox(height: 4),
            Text(
              'Mientras nadie la tome, cualquier técnico puede hacerlo.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: esquema.onSurfaceVariant,
              ),
            ),
          ],
          if (estado == EstadoOrden.enReparacion &&
              detalle.resumen.tecnico != null)
            Text(
              'Responsable: ${detalle.resumen.tecnico!.nombre}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: esquema.onSurfaceVariant,
              ),
            ),
          if (detalle.resumen.estado == EstadoOrden.lista)
            Text(
              'El equipo está listo para entregar al cliente.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: esquema.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _tomarOrden(BuildContext context, WidgetRef ref) async {
    final tecnicos =
        ref.read(tecnicosActivosProvider).value ?? const <Tecnico>[];
    if (tecnicos.isEmpty) {
      _mostrarResultado(
        context,
        'No hay técnicos activos. Agrega uno desde la pantalla de técnicos.',
        null,
      );
      return;
    }

    final tecnicoId = await mostrarDialogoTecnico(context, tecnicos);
    if (tecnicoId == null || !context.mounted) return;

    final error = await ref
        .read(accionesTallerProvider.notifier)
        .tomarOrden(
          ordenId: detalle.resumen.orden.id,
          tecnicoId: tecnicoId,
        );
    if (!context.mounted) return;
    _mostrarResultado(
      context,
      error,
      'Orden tomada. Ahora está en reparación.',
    );
  }

  Future<void> _cambiarEstado(
    BuildContext context,
    WidgetRef ref,
    EstadoOrden nuevo,
  ) async {
    final orden = detalle.resumen.orden;

    if (nuevo == EstadoOrden.cancelada) {
      final confirmado = await confirmarAccion(
        context,
        titulo: 'Cancelar orden',
        mensaje:
            'La orden quedará cancelada y no podrá modificarse. '
            'Los repuestos usados no se devuelven automáticamente.',
        textoConfirmar: 'Sí, cancelar',
        destructivo: true,
      );
      if (!confirmado || !context.mounted) return;
    }

    if (nuevo == EstadoOrden.entregada) {
      final confirmado = await confirmarAccion(
        context,
        titulo: 'Entregar orden',
        mensaje:
            'Se registrará la entrega del equipo. '
            'Total a cobrar: ${formatearMoneda(detalle.total)}.',
        textoConfirmar: 'Entregar',
      );
      if (!confirmado || !context.mounted) return;
    }

    final error = await ref
        .read(accionesTallerProvider.notifier)
        .cambiarEstado(ordenId: orden.id, nuevoEstado: nuevo);
    if (!context.mounted) return;
    _mostrarResultado(context, error, _mensajeExito(nuevo));
  }

  String _mensajeExito(EstadoOrden nuevo) {
    return switch (nuevo) {
      EstadoOrden.enReparacion => 'La orden vuelve a reparación.',
      EstadoOrden.lista => 'Orden lista para entregar.',
      EstadoOrden.entregada => 'Orden entregada al cliente.',
      EstadoOrden.cancelada => 'Orden cancelada.',
      EstadoOrden.recibida => 'Orden actualizada.',
    };
  }
}

class _SeccionTrabajos extends ConsumerWidget {
  const _SeccionTrabajos({required this.detalle, required this.editable});

  final DetalleOrden detalle;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final esquema = Theme.of(context).colorScheme;

    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SeccionTitulo(
            titulo: 'Mano de obra',
            subtitulo: detalle.trabajos.isEmpty
                ? 'Sin trabajos registrados'
                : '${detalle.trabajos.length} trabajo(s)',
            icono: Icons.build_outlined,
            accion: editable
                ? IconButton(
                    tooltip: 'Agregar trabajo',
                    onPressed: () => _agregar(context, ref),
                    icon: const Icon(Icons.add_circle_outline),
                  )
                : null,
          ),
          const SizedBox(height: 8),
          if (detalle.trabajos.isEmpty)
            Text(
              'Anota aquí los trabajos realizados y su costo.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: esquema.onSurfaceVariant,
              ),
            )
          else
            for (final trabajo in detalle.trabajos)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.check_circle_outline, size: 16),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trabajo.descripcion,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            formatearFecha(trabajo.fecha),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: esquema.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatearMoneda(trabajo.costoManoObra),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (editable)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Quitar trabajo',
                        onPressed: () => _eliminar(context, ref, trabajo),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: esquema.error,
                        ),
                      ),
                  ],
                ),
              ),
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Divider(),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total mano de obra',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                formatearMoneda(detalle.totalManoObra),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _agregar(BuildContext context, WidgetRef ref) async {
    final resultado = await mostrarDialogoTrabajo(context);
    if (resultado == null || !context.mounted) return;

    final error = await ref
        .read(accionesTallerProvider.notifier)
        .agregarTrabajo(
          ordenId: detalle.resumen.orden.id,
          descripcion: resultado.descripcion,
          costoManoObra: resultado.costo,
        );
    if (!context.mounted) return;
    _mostrarResultado(context, error, 'Trabajo agregado.');
  }

  Future<void> _eliminar(
    BuildContext context,
    WidgetRef ref,
    Trabajo trabajo,
  ) async {
    final confirmado = await confirmarAccion(
      context,
      titulo: 'Quitar trabajo',
      mensaje: 'Se quitará "${trabajo.descripcion}" de la orden.',
      textoConfirmar: 'Quitar',
      destructivo: true,
    );
    if (!confirmado || !context.mounted) return;

    final error = await ref
        .read(accionesTallerProvider.notifier)
        .eliminarTrabajo(trabajo.id);
    if (!context.mounted) return;
    _mostrarResultado(context, error, 'Trabajo eliminado.');
  }
}

class _SeccionRepuestos extends ConsumerWidget {
  const _SeccionRepuestos({required this.detalle, required this.editable});

  final DetalleOrden detalle;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final esquema = Theme.of(context).colorScheme;

    return Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SeccionTitulo(
            titulo: 'Repuestos',
            subtitulo: detalle.repuestos.isEmpty
                ? 'Sin repuestos usados'
                : '${detalle.repuestos.length} repuesto(s)',
            icono: Icons.memory_outlined,
            accion: editable
                ? IconButton(
                    tooltip: 'Usar repuesto',
                    onPressed: () => _agregar(context, ref),
                    icon: const Icon(Icons.add_circle_outline),
                  )
                : null,
          ),
          const SizedBox(height: 8),
          if (detalle.repuestos.isEmpty)
            Text(
              'Al usar un repuesto, las existencias del almacén bajan '
              'automáticamente.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: esquema.onSurfaceVariant,
              ),
            )
          else
            for (final linea in detalle.repuestos)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.inventory_2_outlined, size: 16),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${linea.uso.cantidad} × ${linea.repuesto.nombre}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            '${linea.repuesto.codigo} · '
                            '${formatearMoneda(linea.uso.precioUnitario)} c/u',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: esquema.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatearMoneda(linea.subtotal),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (editable)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Devolver al almacén',
                        onPressed: () => _eliminar(context, ref, linea),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: esquema.error,
                        ),
                      ),
                  ],
                ),
              ),
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Divider(),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total repuestos',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                formatearMoneda(detalle.totalRepuestos),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _agregar(BuildContext context, WidgetRef ref) async {
    final repuestos =
        ref.read(repuestosDisponiblesProvider).value ?? const <Repuesto>[];
    if (repuestos.isEmpty) {
      _mostrarResultado(
        context,
        'No hay repuestos en el almacén.',
        null,
      );
      return;
    }

    final resultado = await mostrarDialogoRepuesto(context, repuestos);
    if (resultado == null || !context.mounted) return;

    final error = await ref
        .read(accionesTallerProvider.notifier)
        .agregarRepuesto(
          ordenId: detalle.resumen.orden.id,
          repuestoId: resultado.repuestoId,
          cantidad: resultado.cantidad,
        );
    if (!context.mounted) return;
    _mostrarResultado(
      context,
      error,
      'Repuesto agregado y descontado del almacén.',
    );
  }

  Future<void> _eliminar(
    BuildContext context,
    WidgetRef ref,
    RepuestoUsadoDetalle linea,
  ) async {
    final confirmado = await confirmarAccion(
      context,
      titulo: 'Devolver repuesto',
      mensaje:
          'Se quitarán ${linea.uso.cantidad} unidad(es) de '
          '"${linea.repuesto.nombre}" y volverán al almacén.',
      textoConfirmar: 'Devolver',
    );
    if (!confirmado || !context.mounted) return;

    final error = await ref
        .read(accionesTallerProvider.notifier)
        .eliminarRepuestoUsado(linea.uso.id);
    if (!context.mounted) return;
    _mostrarResultado(context, error, 'Repuesto devuelto al almacén.');
  }
}

class _TarjetaTotales extends StatelessWidget {
  const _TarjetaTotales({required this.detalle});

  final DetalleOrden detalle;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Tarjeta(
      color: esquema.primaryContainer.withValues(alpha: 0.35),
      child: Column(
        children: [
          const SeccionTitulo(
            titulo: 'Total de la orden',
            icono: Icons.receipt_long_outlined,
          ),
          const SizedBox(height: 12),
          _fila(context, 'Mano de obra', detalle.totalManoObra),
          const SizedBox(height: 6),
          _fila(context, 'Repuestos', detalle.totalRepuestos),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total a cobrar',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                formatearMoneda(detalle.total),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: esquema.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fila(BuildContext context, String etiqueta, double valor) {
    return Row(
      children: [
        Expanded(
          child: Text(
            etiqueta,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          formatearMoneda(valor),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

void _mostrarResultado(
  BuildContext context,
  String? error,
  String? mensajeExito,
) {
  final mensaje = error ?? mensajeExito;
  if (mensaje == null) return;

  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: error == null
            ? null
            : Theme.of(context).colorScheme.error,
      ),
    );
}

/// Abre el detalle de una orden.
Future<void> abrirDetalleOrden(BuildContext context, int ordenId) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DetalleOrdenScreen(ordenId: ordenId),
    ),
  );
}
