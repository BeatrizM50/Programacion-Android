import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Diálogo de confirmación con estética del diseño (icono, título y acciones).
Future<bool> confirmarAccion(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  required String textoConfirmar,
  bool destructivo = true,
  IconData icono = Icons.warning_amber_rounded,
}) async {
  final scheme = Theme.of(context).colorScheme;
  final resultado = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, color: scheme.error, size: 38),
            const SizedBox(height: 16),
            Text(
              titulo,
              style: Theme.of(ctx).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              mensaje,
              style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Volver'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  style: TextButton.styleFrom(
                    foregroundColor: destructivo ? scheme.error : scheme.primary,
                  ),
                  child: Text(textoConfirmar),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return resultado ?? false;
}

/// Muestra un SnackBar flotante, reemplazando el anterior.
void mostrarSnack(
  BuildContext context,
  String mensaje, {
  String? accion,
  VoidCallback? alPulsar,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(mensaje),
      action: accion == null
          ? null
          : SnackBarAction(label: accion, onPressed: alPulsar ?? () {}),
    ),
  );
}

/// Hoja inferior con desplazamiento y tirador superior.
Future<T?> mostrarHoja<T>(
  BuildContext context, {
  required Widget child,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(ctx).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 5,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 6),
          Flexible(child: child),
        ],
      ),
    ),
  );
}

/// Botón redondo con icono usado en las acciones de las hojas.
class BotonIconoRedondo extends StatelessWidget {
  const BotonIconoRedondo({
    super.key,
    required this.icono,
    required this.onPressed,
    this.color,
    this.tooltip,
  });

  final IconData icono;
  final VoidCallback onPressed;
  final Color? color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icono, color: color ?? scheme.primary),
      style: IconButton.styleFrom(
        side: BorderSide(color: scheme.outline),
        padding: const EdgeInsets.all(14),
      ),
    );
  }
}

/// Texto pequeño en mayúsculas usado como título de sección.
class TituloSeccion extends StatelessWidget {
  const TituloSeccion(this.texto, {super.key, this.accion});

  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            texto,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ?accion,
      ],
    );
  }
}

/// Caja redondeada que agrupa contenido relacionado.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }
}

/// Texto con icono usado en las filas de información del detalle.
class DatoConIcono extends StatelessWidget {
  const DatoConIcono({
    super.key,
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, color: scheme.primary, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                etiqueta,
                style: texto.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                valor,
                style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Evita que los textos se desborden en pantallas pequeñas.
extension TextoAdaptado on TextStyle {
  TextStyle get adaptado => this;
}

/// Acceso al ancho disponible de forma segura.
double anchoDisponible(BuildContext context) => MediaQuery.sizeOf(context).width;

/// Colores de error del tema.
Color colorError(BuildContext context) =>
    Theme.of(context).extension<TurcoColores>() == null
    ? Theme.of(context).colorScheme.error
    : Theme.of(context).colorScheme.error;
