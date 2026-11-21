import 'package:flutter/material.dart';

import '../../data/database/app_database.dart';

typedef DatosRepuesto = ({
  String nombre,
  String codigo,
  double precio,
  int existencias,
  int stockMinimo,
});

/// Formulario para crear o editar un repuesto del almacén.
Future<DatosRepuesto?> mostrarFormularioRepuesto(
  BuildContext context, {
  Repuesto? repuesto,
}) {
  return showDialog<DatosRepuesto>(
    context: context,
    builder: (_) => _FormularioRepuesto(repuesto: repuesto),
  );
}

class _FormularioRepuesto extends StatefulWidget {
  const _FormularioRepuesto({this.repuesto});

  final Repuesto? repuesto;

  @override
  State<_FormularioRepuesto> createState() => _FormularioRepuestoState();
}

class _FormularioRepuestoState extends State<_FormularioRepuesto> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _codigo;
  late final TextEditingController _precio;
  late final TextEditingController _existencias;
  late final TextEditingController _stockMinimo;

  @override
  void initState() {
    super.initState();
    final repuesto = widget.repuesto;
    _nombre = TextEditingController(text: repuesto?.nombre ?? '');
    _codigo = TextEditingController(text: repuesto?.codigo ?? '');
    _precio = TextEditingController(
      text: repuesto == null ? '' : _formatearNumero(repuesto.precio),
    );
    _existencias = TextEditingController(
      text: repuesto?.existencias.toString() ?? '0',
    );
    _stockMinimo = TextEditingController(
      text: repuesto?.stockMinimo.toString() ?? '3',
    );
  }

  @override
  void dispose() {
    _nombre.dispose();
    _codigo.dispose();
    _precio.dispose();
    _existencias.dispose();
    _stockMinimo.dispose();
    super.dispose();
  }

  String _formatearNumero(double valor) {
    return valor == valor.roundToDouble()
        ? valor.toStringAsFixed(0)
        : valor.toStringAsFixed(2);
  }

  double? _parsearDouble(String texto) {
    return double.tryParse(texto.trim().replaceAll(',', '.'));
  }

  void _guardar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop((
      nombre: _nombre.text.trim(),
      codigo: _codigo.text.trim(),
      precio: _parsearDouble(_precio.text) ?? 0,
      existencias: int.parse(_existencias.text.trim()),
      stockMinimo: int.parse(_stockMinimo.text.trim()),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.repuesto != null;

    return AlertDialog(
      title: Text(editando ? 'Editar repuesto' : 'Nuevo repuesto'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nombre,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Ej. Pantalla OLED 6.1"',
                ),
                validator: (valor) =>
                    (valor == null || valor.trim().isEmpty)
                    ? 'Escribe el nombre del repuesto.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _codigo,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Código',
                  hintText: 'Ej. PANT-OLED-61',
                ),
                validator: (valor) =>
                    (valor == null || valor.trim().isEmpty)
                    ? 'El código es obligatorio y único.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _precio,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Precio unitario',
                  prefixText: r'$ ',
                ),
                validator: (valor) {
                  final numero = _parsearDouble(valor ?? '');
                  if (numero == null) return 'Escribe un precio válido.';
                  if (numero < 0) return 'El precio no puede ser negativo.';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _existencias,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Existencias',
                      ),
                      validator: (valor) {
                        final numero = int.tryParse(valor?.trim() ?? '');
                        if (numero == null) return 'Número inválido';
                        if (numero < 0) return 'No puede ser negativo';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stockMinimo,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stock mínimo',
                      ),
                      validator: (valor) {
                        final numero = int.tryParse(valor?.trim() ?? '');
                        if (numero == null) return 'Número inválido';
                        if (numero < 0) return 'No puede ser negativo';
                        return null;
                      },
                    ),
                  ),
                ],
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
          onPressed: _guardar,
          child: Text(editando ? 'Guardar' : 'Agregar'),
        ),
      ],
    );
  }
}
