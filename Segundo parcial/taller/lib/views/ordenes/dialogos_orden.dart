import 'package:flutter/material.dart';

import '../../core/formato.dart';
import '../../data/database/app_database.dart';
import '../widgets/insignias.dart';

typedef ResultadoTrabajo = ({String descripcion, double costo});
typedef ResultadoRepuesto = ({int repuestoId, int cantidad});

double? _parsearNumero(String texto) {
  return double.tryParse(texto.trim().replaceAll(',', '.'));
}

/// Diálogo para registrar un trabajo y su costo de mano de obra.
Future<ResultadoTrabajo?> mostrarDialogoTrabajo(BuildContext context) {
  return showDialog<ResultadoTrabajo>(
    context: context,
    builder: (_) => const _DialogoTrabajo(),
  );
}

class _DialogoTrabajo extends StatefulWidget {
  const _DialogoTrabajo();

  @override
  State<_DialogoTrabajo> createState() => _DialogoTrabajoState();
}

class _DialogoTrabajoState extends State<_DialogoTrabajo> {
  final _formKey = GlobalKey<FormState>();
  final _descripcion = TextEditingController();
  final _costo = TextEditingController();

  @override
  void dispose() {
    _descripcion.dispose();
    _costo.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop((
      descripcion: _descripcion.text.trim(),
      costo: _parsearNumero(_costo.text) ?? 0,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Agregar trabajo'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _descripcion,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Trabajo realizado',
                hintText: 'Ej. Cambio de pantalla',
              ),
              validator: (valor) =>
                  (valor == null || valor.trim().isEmpty)
                  ? 'Describe el trabajo realizado.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _costo,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Costo de mano de obra',
                prefixText: r'$ ',
              ),
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) return null;
                final numero = _parsearNumero(valor);
                if (numero == null) return 'Escribe un número válido.';
                if (numero < 0) return 'El costo no puede ser negativo.';
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _guardar, child: const Text('Agregar')),
      ],
    );
  }
}

/// Diálogo para elegir un repuesto del almacén y la cantidad a usar.
Future<ResultadoRepuesto?> mostrarDialogoRepuesto(
  BuildContext context,
  List<Repuesto> repuestos,
) {
  return showDialog<ResultadoRepuesto>(
    context: context,
    builder: (_) => _DialogoRepuesto(repuestos: repuestos),
  );
}

class _DialogoRepuesto extends StatefulWidget {
  const _DialogoRepuesto({required this.repuestos});

  final List<Repuesto> repuestos;

  @override
  State<_DialogoRepuesto> createState() => _DialogoRepuestoState();
}

class _DialogoRepuestoState extends State<_DialogoRepuesto> {
  final _formKey = GlobalKey<FormState>();
  final _cantidad = TextEditingController(text: '1');
  int? _repuestoId;

  Repuesto? get _seleccionado {
    if (_repuestoId == null) return null;
    for (final repuesto in widget.repuestos) {
      if (repuesto.id == _repuestoId) return repuesto;
    }
    return null;
  }

  @override
  void dispose() {
    _cantidad.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop((
      repuestoId: _repuestoId!,
      cantidad: int.parse(_cantidad.text.trim()),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final disponibles = widget.repuestos
        .where((repuesto) => repuesto.existencias > 0)
        .toList(growable: false);

    if (disponibles.isEmpty) {
      return AlertDialog(
        title: const Text('Sin repuestos disponibles'),
        content: const Text(
          'Todos los repuestos del almacén están agotados. '
          'Actualiza las existencias desde el inventario.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      );
    }

    final seleccionado = _seleccionado;

    return AlertDialog(
      title: const Text('Usar repuesto'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _repuestoId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Repuesto'),
              items: [
                for (final repuesto in disponibles)
                  DropdownMenuItem(
                    value: repuesto.id,
                    child: Text(
                      '${repuesto.nombre} · ${repuesto.existencias} disp.',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (valor) => setState(() => _repuestoId = valor),
              validator: (valor) =>
                  valor == null ? 'Selecciona un repuesto.' : null,
            ),
            if (seleccionado != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  StockBadge(
                    existencias: seleccionado.existencias,
                    stockMinimo: seleccionado.stockMinimo,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formatearMoneda(seleccionado.precio),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _cantidad,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Cantidad'),
              validator: (valor) {
                final numero = int.tryParse(valor?.trim() ?? '');
                if (numero == null || numero <= 0) {
                  return 'Escribe una cantidad mayor que cero.';
                }
                final repuesto = _seleccionado;
                if (repuesto != null && numero > repuesto.existencias) {
                  return 'Solo hay ${repuesto.existencias} unidades.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _guardar, child: const Text('Usar repuesto')),
      ],
    );
  }
}

/// Diálogo para editar el diagnóstico de la orden.
Future<String?> mostrarDialogoDiagnostico(
  BuildContext context,
  String? diagnosticoActual,
) {
  return showDialog<String>(
    context: context,
    builder: (context) {
      final controller = TextEditingController(text: diagnosticoActual ?? '');
      return AlertDialog(
        title: const Text('Diagnóstico'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 4,
          minLines: 2,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Resultado del diagnóstico técnico',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      );
    },
  );
}

/// Diálogo para elegir al técnico que toma la orden.
Future<int?> mostrarDialogoTecnico(
  BuildContext context,
  List<Tecnico> tecnicos,
) {
  return showDialog<int>(
    context: context,
    builder: (context) {
      int? seleccionado;
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('¿Quién toma la orden?'),
          content: SizedBox(
            width: 320,
            child: RadioGroup<int>(
              groupValue: seleccionado,
              onChanged: (valor) => setState(() => seleccionado = valor),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final tecnico in tecnicos)
                    RadioListTile<int>(
                      value: tecnico.id,
                      contentPadding: EdgeInsets.zero,
                      title: Text(tecnico.nombre),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: seleccionado == null
                  ? null
                  : () => Navigator.of(context).pop(seleccionado),
              child: const Text('Tomar orden'),
            ),
          ],
        ),
      );
    },
  );
}
