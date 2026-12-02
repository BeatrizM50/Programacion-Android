import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formato.dart';
import '../../data/models.dart';
import '../../state/providers.dart';

class PreciosPage extends ConsumerWidget {
  const PreciosPage({super.key});

  static const Map<String, Color> _colores = {
    'A': Color(0xFF2E7D32),
    'B': Color(0xFFEF6C00),
    'C': Color(0xFFC62828),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final productos = session.productos;
    final scheme = Theme.of(context).colorScheme;
    final factores =
        session.configuracion?.factoresCalidad ??
        const {'A': 1.0, 'B': 0.7, 'C': 0.4};

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(sessionProvider.notifier).sincronizar();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Text(
            'Precios vigentes',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            'El precio de un lote ya aceptado no cambia aunque el centro actualice el catálogo.',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Factores de calidad',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lo que recibes se calcula así: peso neto × precio por kilo × factor.',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final calidad in const ['A', 'B', 'C'])
                    _FactorFila(
                      calidad: calidad,
                      factor: factores[calidad] ?? 0,
                      color: _colores[calidad] ?? scheme.primary,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Productos',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (productos.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.sell_outlined, color: scheme.outline),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No hay productos cargados. Actualiza cuando tengas conexión.',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            for (final producto in productos)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ProductoCard(
                  producto: producto,
                  factores: factores,
                  colores: _colores,
                ),
              ),
          const SizedBox(height: 12),
          Text(
            session.ultimaSincronizacion == null
                ? 'Sin datos sincronizados todavía.'
                : 'Datos actualizados: ${fechaHoraLocal(session.ultimaSincronizacion!)}',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _FactorFila extends StatelessWidget {
  const _FactorFila({
    required this.calidad,
    required this.factor,
    required this.color,
  });

  final String calidad;
  final double factor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Text(
              calidad,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text('Calidad $calidad')),
          Text(
            porcentajeFactor(factor),
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _ProductoCard extends StatelessWidget {
  const _ProductoCard({
    required this.producto,
    required this.factores,
    required this.colores,
  });

  final Producto producto;
  final Map<String, double> factores;
  final Map<String, Color> colores;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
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
                  child: Icon(Icons.eco, color: scheme.primary, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        producto.nombre,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Vida útil: ${producto.vidaUtilDias} días',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      dinero(producto.precioKg),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                    Text(
                      'por kg',
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final calidad in const ['A', 'B', 'C'])
                  _PrecioCalidad(
                    calidad: calidad,
                    precio: producto.precioKg * (factores[calidad] ?? 0),
                    color: colores[calidad] ?? scheme.primary,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PrecioCalidad extends StatelessWidget {
  const _PrecioCalidad({
    required this.calidad,
    required this.precio,
    required this.color,
  });

  final String calidad;
  final double precio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Calidad $calidad: ${dinero(precio)}/kg',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
