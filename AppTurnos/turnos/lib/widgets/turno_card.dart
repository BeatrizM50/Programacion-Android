import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/app_theme.dart';
import '../utils/formato.dart';
import 'estado_badge.dart';

/// Tarjeta de un turno en la lista de la Agenda.
class TurnoCard extends StatelessWidget {
  const TurnoCard({
    super.key,
    required this.cliente,
    required this.servicios,
    required this.estilista,
    required this.estado,
    required this.inicio,
    required this.fin,
    this.onTap,
    this.onLongPress,
  });

  final String cliente;
  final String servicios;
  final String estilista;
  final EstadoTurno estado;
  final DateTime inicio;
  final DateTime fin;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  Color _colorBarra(TurcoColores c) => switch (estado) {
    EstadoTurno.programado => c.barraProgramado,
    EstadoTurno.completado => c.barraCompletado,
    EstadoTurno.cancelado => c.barraCancelado,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colores = context.turco;
    final texto = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _colorBarra(colores),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 62,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              Formato.hora(inicio),
                              style: texto.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              Formato.hora(fin),
                              style: texto.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cliente,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: texto.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              servicios,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: texto.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.person_outline,
                                  size: 17,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    estilista,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: texto.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: EstadoBadge(estado: estado),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
