import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/app_theme.dart';

/// Píldora de estado de un turno con los colores del diseño.
class EstadoBadge extends StatelessWidget {
  const EstadoBadge({super.key, required this.estado, this.compacto = false});

  final EstadoTurno estado;
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final c = context.turco;
    final (fondo, texto) = switch (estado) {
      EstadoTurno.programado => (c.estadoProgramadoFondo, c.estadoProgramadoTexto),
      EstadoTurno.completado => (c.estadoCompletadoFondo, c.estadoCompletadoTexto),
      EstadoTurno.cancelado => (c.estadoCanceladoFondo, c.estadoCanceladoTexto),
    };
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compacto ? 10 : 14,
        vertical: compacto ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        estado.etiqueta,
        style: TextStyle(
          color: texto,
          fontWeight: FontWeight.w700,
          fontSize: compacto ? 12 : 13,
        ),
      ),
    );
  }
}
