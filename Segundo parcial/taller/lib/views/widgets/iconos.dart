import 'package:flutter/material.dart';

import '../../domain/tipo_equipo.dart';

IconData iconoParaTipo(TipoEquipo tipo) {
  return switch (tipo) {
    TipoEquipo.celular => Icons.smartphone,
    TipoEquipo.tablet => Icons.tablet_android,
    TipoEquipo.laptop => Icons.laptop_mac,
    TipoEquipo.otro => Icons.devices_other,
  };
}

/// Icono en un círculo suave, usado en las tarjetas de equipo.
class IconoEquipo extends StatelessWidget {
  const IconoEquipo({super.key, required this.tipo, this.tamano = 42});

  final TipoEquipo tipo;
  final double tamano;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: esquema.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        iconoParaTipo(tipo),
        size: tamano * 0.5,
        color: esquema.primary,
      ),
    );
  }
}
