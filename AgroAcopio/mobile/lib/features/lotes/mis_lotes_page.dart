import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/estados.dart';
import '../../core/formato.dart';
import '../../data/models.dart';
import '../../shared/widgets/comunes.dart';
import '../../state/providers.dart';
import '../../state/session_state.dart';
import 'lote_detalle_page.dart';

class MisLotesPage extends ConsumerStatefulWidget {
  const MisLotesPage({super.key});

  @override
  ConsumerState<MisLotesPage> createState() => _MisLotesPageState();
}

class _MisLotesPageState extends ConsumerState<MisLotesPage> {
  String _filtro = 'todos';

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final todos = session.lotesRecientes;
    final lotes = _filtro == 'todos'
        ? todos
        : todos.where((lote) => lote.estado == _filtro).toList();

    final conteos = <String, int>{'todos': todos.length};
    for (final estado in estadosLote) {
      conteos[estado] = todos.where((lote) => lote.estado == estado).length;
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(sessionProvider.notifier).sincronizar();
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _Encabezado(session: session, total: todos.length),
          ),
          SliverToBoxAdapter(
            child: _Filtros(
              seleccionado: _filtro,
              conteos: conteos,
              onCambio: (valor) => setState(() => _filtro = valor),
            ),
          ),
          if (lotes.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EstadoVacio(
                icono: Icons.inventory_2_outlined,
                titulo: _filtro == 'todos'
                    ? 'Aún no tienes lotes'
                    : 'No hay lotes en esta etapa',
                mensaje: _filtro == 'todos'
                    ? 'Anuncia tu primera entrega desde la pestaña Anunciar.'
                    : 'Prueba con otra etapa del proceso.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              sliver: SliverList.separated(
                itemCount: lotes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, indice) => _LoteCard(lote: lotes[indice]),
              ),
            ),
        ],
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.session, required this.total});

  final SessionState session;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final nombre = session.productor?.nombre ?? '';
    final primerNombre = nombre.isEmpty ? 'productor' : nombre.split(' ').first;

    final enProceso = session.lotes
        .where(
          (lote) => const [
            'anunciado',
            'recibido',
            'en_control',
          ].contains(lote.estado),
        )
        .length;
    final aceptados = session.lotes
        .where((lote) => lote.estado == 'aceptado')
        .length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hola, $primerNombre',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            total == 0
                ? 'Todavía no has anunciado entregas.'
                : 'Sigue aquí el estado de tus $total lotes.',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _Resumen(
                  icono: Icons.hourglass_top,
                  valor: '$enProceso',
                  etiqueta: 'En proceso',
                  color: const Color(0xFFEF6C00),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Resumen(
                  icono: Icons.check_circle_outline,
                  valor: '$aceptados',
                  etiqueta: 'Aceptados',
                  color: const Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  const _Resumen({
    required this.icono,
    required this.valor,
    required this.etiqueta,
    required this.color,
  });

  final IconData icono;
  final String valor;
  final String etiqueta;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icono, color: color, size: 22),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valor,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  etiqueta,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Filtros extends StatelessWidget {
  const _Filtros({
    required this.seleccionado,
    required this.conteos,
    required this.onCambio,
  });

  final String seleccionado;
  final Map<String, int> conteos;
  final ValueChanged<String> onCambio;

  @override
  Widget build(BuildContext context) {
    final opciones = ['todos', ...estadosLote];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: opciones.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, indice) {
          final valor = opciones[indice];
          final etiqueta = valor == 'todos' ? 'Todos' : etiquetaEstado(valor);
          return ChoiceChip(
            label: Text('$etiqueta (${conteos[valor] ?? 0})'),
            selected: seleccionado == valor,
            showCheckmark: false,
            onSelected: (_) => onCambio(valor),
          );
        },
      ),
    );
  }
}

class _LoteCard extends StatelessWidget {
  const _LoteCard({required this.lote});

  final Lote lote;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => LoteDetallePage(loteId: lote.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.eco, color: scheme.primary, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lote.productoNombre.isEmpty
                              ? 'Producto'
                              : lote.productoNombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${lote.codigo} · ${fechaCorta(lote.created)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  EstadoBadge(estado: lote.estado, compacto: true),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _MiniDato(
                      etiqueta: lote.estaAceptado
                          ? 'Peso neto'
                          : 'Cantidad estimada',
                      valor: lote.estaAceptado
                          ? kilos(lote.pesoNeto)
                          : kilos(lote.cantidadEstimada),
                    ),
                  ),
                  if (lote.estaAceptado)
                    Expanded(
                      child: _MiniDato(
                        etiqueta: 'Valor',
                        valor: dinero(lote.valor),
                      ),
                    ),
                  if (lote.estado == 'rechazado')
                    Expanded(
                      flex: 2,
                      child: _MiniDato(
                        etiqueta: 'Motivo',
                        valor: lote.motivoRechazo.isEmpty
                            ? '—'
                            : lote.motivoRechazo,
                        maxLineas: 2,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniDato extends StatelessWidget {
  const _MiniDato({
    required this.etiqueta,
    required this.valor,
    this.maxLineas = 1,
  });

  final String etiqueta;
  final String valor;
  final int maxLineas;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          etiqueta,
          style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        Text(
          valor,
          maxLines: maxLineas,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
