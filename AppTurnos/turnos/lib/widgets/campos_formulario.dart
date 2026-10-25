import 'package:flutter/material.dart';

/// Mensaje de error de un campo del formulario.
///
/// Se dibuja con el icono de alerta y el texto en rojo, tal y como aparece en
/// las maquetas de los formularios.
class MensajeErrorCampo extends StatelessWidget {
  const MensajeErrorCampo(this.mensaje, {super.key});

  /// Explica por qué el campo no es válido.
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.error_outline, size: 13, color: scheme.error),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            mensaje,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
        ),
      ],
    );
  }
}

/// Etiqueta de un campo de formulario.
///
/// Se pinta de rojo cuando el campo tiene un error pendiente de corregir.
class EtiquetaCampo extends StatelessWidget {
  const EtiquetaCampo(this.texto, {super.key, this.error = false});

  /// Texto de la etiqueta.
  final String texto;

  /// True si el campo está marcado como inválido.
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text(
      texto,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w500,
        color: error ? scheme.error : scheme.onSurfaceVariant,
      ),
    );
  }
}

/// Construye el mensaje de error de los campos de texto.
///
/// Se pasa como `errorBuilder` de `TextFormField` para que el error salga con
/// el icono de alerta en lugar del texto plano de Material.
Widget construirErrorCampo(BuildContext context, String mensaje) =>
    MensajeErrorCampo(mensaje);

/// Marco rojo de los campos obligatorios que todavía no se han rellenado.
///
/// Se aplica como `enabledBorder` del campo: mientras esté vacío se dibuja
/// enmarcado en rojo, y al rellenarlo vuelve al contorno normal del tema.
OutlineInputBorder bordePendiente(Color color) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(12),
  borderSide: BorderSide(color: color, width: 2),
);
