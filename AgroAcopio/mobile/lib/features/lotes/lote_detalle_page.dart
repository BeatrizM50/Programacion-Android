import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/estados.dart';
import '../../core/formato.dart';
import '../../data/models.dart';
import '../../shared/widgets/comunes.dart';
import '../../state/providers.dart';

class LoteDetallePage extends ConsumerStatefulWidget {
  const LoteDetallePage({super.key, required this.loteId});

  final String loteId;

  @override
  ConsumerState<LoteDetallePage> createState() => _LoteDetallePageState();
}

class _LoteDetallePageState extends ConsumerState<LoteDetallePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(sessionProvider.notifier).refrescarEventos(widget.loteId),
    );
  }

  void _avisar(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _cancelar(Lote lote) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Cancelar anuncio'),
        content: Text(
          '¿Seguro que quieres cancelar el lote ${lote.codigo}? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contexto).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(contexto).pop(true),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    if (confirmado != true) return;

    try {
      await ref.read(sessionProvider.notifier).cancelar(lote);
      _avisar('Anuncio cancelado.');
    } on AppException catch (error) {
      _avisar(error.mensaje);
    } catch (error) {
      _avisar(mensajeDeError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final lote = session.lotePorId(widget.loteId);
    final baseUrl = ref.watch(apiProvider).baseUrl;

    if (lote == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lote')),
        body: const EstadoVacio(
          icono: Icons.search_off,
          titulo: 'Lote no encontrado',
          mensaje: 'Vuelve a la lista y actualiza los datos.',
        ),
      );
    }

    final eventos = session.eventosDelLote(lote.id);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(lote.codigo),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: () async {
              await ref.read(sessionProvider.notifier).sincronizar();
              await ref
                  .read(sessionProvider.notifier)
                  .refrescarEventos(lote.id);
            },
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(sessionProvider.notifier).sincronizar();
          await ref.read(sessionProvider.notifier).refrescarEventos(lote.id);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            _Cabecera(lote: lote),
            if (lote.estaRechazado) ...[
              const SizedBox(height: 12),
              Card(
                color: const Color(0xFFFFEBEE),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.block, color: Color(0xFFC62828)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Motivo del rechazo',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFC62828),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lote.motivoRechazo.isEmpty
                                  ? 'El centro no indicó un motivo.'
                                  : lote.motivoRechazo,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            _DatosLote(lote: lote),
            if (lote.fotos.isNotEmpty) ...[
              const SizedBox(height: 12),
              _Fotos(lote: lote, baseUrl: baseUrl),
            ],
            const SizedBox(height: 12),
            _Historial(eventos: eventos),
            if (lote.puedeCancelar) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: session.enLinea ? () => _cancelar(lote) : null,
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('Cancelar anuncio'),
              ),
              if (!session.enLinea) ...[
                const SizedBox(height: 8),
                Text(
                  'Necesitas conexión para cancelar el anuncio.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _Cabecera extends StatelessWidget {
  const _Cabecera({required this.lote});

  final Lote lote;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.eco, color: scheme.primary, size: 26),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lote.productoNombre.isEmpty
                            ? 'Producto'
                            : lote.productoNombre,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        lote.codigo,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                EstadoBadge(estado: lote.estado),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              descripcionEstado(lote.estado),
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _DatosLote extends StatelessWidget {
  const _DatosLote({required this.lote});

  final Lote lote;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Datos del lote',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _Fila(etiqueta: 'Producto', valor: lote.productoNombre),
            _Fila(
              etiqueta: 'Cantidad estimada',
              valor: kilos(lote.cantidadEstimada),
            ),
            _Fila(
              etiqueta: 'Fecha prevista',
              valor: fechaCorta(lote.fechaPrevista),
            ),
            if (lote.fechaRecepcion.isNotEmpty)
              _Fila(
                etiqueta: 'Fecha de recepción',
                valor: fechaHora(lote.fechaRecepcion),
              ),
            if (lote.fuePesado) ...[
              _Fila(etiqueta: 'Peso bruto', valor: kilos(lote.pesoBruto)),
              _Fila(
                etiqueta: 'Peso del recipiente',
                valor: kilos(lote.pesoRecipiente),
              ),
              _Fila(etiqueta: 'Peso neto', valor: kilos(lote.pesoNeto)),
            ],
            if (lote.estaAceptado) ...[
              _Fila(etiqueta: 'Calidad', valor: lote.calidad),
              _Fila(etiqueta: 'Precio por kilo', valor: dinero(lote.precioKg)),
              if (lote.factorCalidad != null)
                _Fila(
                  etiqueta: 'Factor de calidad',
                  valor: porcentajeFactor(lote.factorCalidad!),
                ),
              _Fila(etiqueta: 'Valor', valor: dinero(lote.valor)),
            ],
            if (lote.vencimiento.isNotEmpty)
              _Fila(
                etiqueta: 'Vencimiento',
                valor: fechaCorta(lote.vencimiento),
              ),
            if (lote.existencia != null)
              _Fila(
                etiqueta: 'Existencia en el almacén',
                valor: kilos(lote.existencia),
              ),
          ],
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              etiqueta,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(
              valor.isEmpty ? '—' : valor,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fotos extends StatelessWidget {
  const _Fotos({required this.lote, required this.baseUrl});

  final Lote lote;
  final String baseUrl;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fotos del anuncio',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: lote.fotos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, indice) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      lote.urlFoto(
                        baseUrl,
                        lote.fotos[indice],
                        thumb: '600x600',
                      ),
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 120,
                        height: 120,
                        color: scheme.surfaceContainerHighest,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: scheme.outline,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Historial extends StatelessWidget {
  const _Historial({required this.eventos});

  final List<Evento> eventos;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timeline, color: scheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Historial',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (eventos.isEmpty)
              Text(
                'Todavía no hay eventos para este lote.',
                style: TextStyle(color: scheme.onSurfaceVariant),
              )
            else
              for (var indice = 0; indice < eventos.length; indice++)
                _EventoFila(
                  evento: eventos[indice],
                  ultimo: indice == eventos.length - 1,
                ),
          ],
        ),
      ),
    );
  }
}

class _EventoFila extends StatelessWidget {
  const _EventoFila({required this.evento, required this.ultimo});

  final Evento evento;
  final bool ultimo;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = EstadoBadge.colores[evento.estadoNuevo] ?? scheme.primary;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 18,
            child: Column(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!ultimo)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: color.withValues(alpha: 0.3),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: ultimo ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      EstadoBadge(estado: evento.estadoNuevo, compacto: true),
                      Text(
                        fechaHora(evento.fecha),
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  if (evento.detalle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      evento.detalle,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
