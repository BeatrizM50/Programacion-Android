import 'package:flutter/material.dart';

import '../../core/formato.dart';
import '../../data/modelos/consultas.dart';
import '../../domain/tipo_equipo.dart';
import 'comunes.dart';
import 'iconos.dart';
import 'insignias.dart';

/// Tarjeta que resume una orden en los listados.
class OrdenCard extends StatelessWidget {
  const OrdenCard({
    super.key,
    required this.resumen,
    this.onTap,
    this.mostrarEquipo = true,
  });

  final OrdenResumen resumen;
  final VoidCallback? onTap;
  final bool mostrarEquipo;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final orden = resumen.orden;

    return Tarjeta(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconoEquipo(tipo: TipoEquipo.desdeNombre(resumen.equipo.tipo)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resumen.descripcionEquipo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${resumen.cliente.nombre} · ${resumen.cliente.telefono}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: esquema.surfaceContainerHighest.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Orden #${orden.id}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  formatearFechaRelativa(orden.fechaRecepcion),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: esquema.onSurfaceVariant,
                  ),
                ),
              ),
              if (!mostrarEquipo && resumen.equipo.numeroSerie.isNotEmpty)
                Text(
                  resumen.equipo.numeroSerie,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: esquema.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          if (mostrarEquipo) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: esquema.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Falla: ${orden.fallaReportada}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.engineering_outlined,
                size: 16,
                color: resumen.tieneResponsable
                    ? esquema.primary
                    : esquema.onSurfaceVariant,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  resumen.tecnico?.nombre ?? 'Sin técnico asignado',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: resumen.tieneResponsable
                        ? esquema.onSurface
                        : esquema.onSurfaceVariant,
                    fontWeight: resumen.tieneResponsable
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatearMoneda(resumen.total),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: esquema.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
