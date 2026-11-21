import 'package:flutter/material.dart';

import '../../domain/estado_orden.dart';
import '../../theme/colores_semanticos.dart';

/// Etiqueta de color con el estado de una orden.
class EstadoBadge extends StatelessWidget {
  const EstadoBadge({super.key, required this.estado});

  final EstadoOrden estado;

  @override
  Widget build(BuildContext context) {
    final (fondo, texto) = switch (estado) {
      EstadoOrden.recibida => ColoresSemanticos.ambar(context),
      EstadoOrden.enReparacion => ColoresSemanticos.azul(context),
      EstadoOrden.lista => ColoresSemanticos.verde(context),
      EstadoOrden.entregada => ColoresSemanticos.neutro(context),
      EstadoOrden.cancelada => ColoresSemanticos.rojo(context),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        estado.etiqueta,
        style: TextStyle(
          color: texto,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

/// Etiqueta de existencias usada en el inventario.
class StockBadge extends StatelessWidget {
  const StockBadge({
    super.key,
    required this.existencias,
    required this.stockMinimo,
  });

  final int existencias;
  final int stockMinimo;

  @override
  Widget build(BuildContext context) {
    final (texto, (fondo, color)) = switch (existencias) {
      0 => ('Sin stock', ColoresSemanticos.rojo(context)),
      final n when n <= stockMinimo => (
        'Bajo · mínimo $stockMinimo',
        ColoresSemanticos.ambar(context),
      ),
      _ => ('$existencias disponibles', ColoresSemanticos.verde(context)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
