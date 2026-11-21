import 'package:flutter/material.dart';

/// Colores semánticos (estado de una orden, existencias) con variante para los
/// temas claro y oscuro. Cada función devuelve `(fondo, color del texto)`.
class ColoresSemanticos {
  const ColoresSemanticos._();

  static bool _oscuro(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static (Color, Color) ambar(BuildContext context) => _oscuro(context)
      ? (const Color(0xFF3A2A10), const Color(0xFFFFC978))
      : (const Color(0xFFFFF1E0), const Color(0xFF9A5B00));

  static (Color, Color) azul(BuildContext context) => _oscuro(context)
      ? (const Color(0xFF12283F), const Color(0xFF8EC5FF))
      : (const Color(0xFFE3F0FF), const Color(0xFF0B5CAD));

  static (Color, Color) verde(BuildContext context) => _oscuro(context)
      ? (const Color(0xFF12301E), const Color(0xFF8AD9A2))
      : (const Color(0xFFE4F5E9), const Color(0xFF1B6E36));

  static (Color, Color) neutro(BuildContext context) => _oscuro(context)
      ? (const Color(0xFF2A323A), const Color(0xFFC3CDD6))
      : (const Color(0xFFECEFF1), const Color(0xFF455A64));

  static (Color, Color) rojo(BuildContext context) => _oscuro(context)
      ? (const Color(0xFF3A1A1A), const Color(0xFFFFA8A8))
      : (const Color(0xFFFDE7E7), const Color(0xFFA32626));

  /// Color de acento (solo texto/icono) para cada significado.
  static Color ambarTexto(BuildContext context) => ambar(context).$2;
  static Color azulTexto(BuildContext context) => azul(context).$2;
  static Color verdeTexto(BuildContext context) => verde(context).$2;
}
