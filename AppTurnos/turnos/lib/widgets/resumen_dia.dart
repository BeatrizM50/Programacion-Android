import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formato.dart';

/// Resumen del día: programados, completados e ingreso estimado.
class ResumenDia extends StatelessWidget {
  const ResumenDia({
    super.key,
    required this.programados,
    required this.completados,
    required this.ingreso,
  });

  final int programados;
  final int completados;
  final double ingreso;

  @override
  Widget build(BuildContext context) {
    final colores = context.turco;
    return Row(
      children: [
        Expanded(
          child: _TarjetaResumen(
            valor: '$programados',
            etiqueta: 'Programados',
            color: colores.barraProgramado,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _TarjetaResumen(
            valor: '$completados',
            etiqueta: 'Completados',
            color: colores.barraCompletado,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _TarjetaResumen(
            valor: Formato.moneda(ingreso),
            etiqueta: 'Ingreso est.',
            color: colores.ingreso,
          ),
        ),
      ],
    );
  }
}

class _TarjetaResumen extends StatelessWidget {
  const _TarjetaResumen({
    required this.valor,
    required this.etiqueta,
    required this.color,
  });

  final String valor;
  final String etiqueta;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            etiqueta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
