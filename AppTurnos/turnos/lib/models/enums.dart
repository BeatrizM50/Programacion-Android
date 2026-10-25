import 'package:flutter/material.dart';

/// Categorías posibles de un servicio del salón.
enum CategoriaServicio {
  corte('Corte'),
  color('Color'),
  barba('Barba'),
  peinado('Peinado'),
  tratamiento('Tratamiento');

  const CategoriaServicio(this.etiqueta);

  /// Texto mostrado en la interfaz.
  final String etiqueta;

  /// Icono representativo de la categoría (el diseño usa iconos en lugar de
  /// fotografías).
  IconData get icono => switch (this) {
    CategoriaServicio.corte => Icons.content_cut,
    CategoriaServicio.color => Icons.palette_outlined,
    CategoriaServicio.barba => Icons.auto_awesome,
    CategoriaServicio.peinado => Icons.auto_fix_high,
    CategoriaServicio.tratamiento => Icons.water_drop_outlined,
  };
}

/// Público al que está dirigido un servicio.
enum Publico {
  mujeres('Mujeres'),
  hombres('Hombres'),
  unisex('Unisex');

  const Publico(this.etiqueta);

  final String etiqueta;
}

/// Género de un cliente.
enum Genero {
  mujer('Mujer'),
  hombre('Hombre');

  const Genero(this.etiqueta);

  final String etiqueta;
}

/// Estado en el que puede encontrarse un turno.
enum EstadoTurno {
  programado('Programado'),
  completado('Completado'),
  cancelado('Cancelado');

  const EstadoTurno(this.etiqueta);

  final String etiqueta;
}
