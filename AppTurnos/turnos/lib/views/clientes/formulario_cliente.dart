import 'package:flutter/material.dart';

import '../../models/cliente.dart';
import '../../models/enums.dart';
import '../../viewmodels/clientes_viewmodel.dart';
import '../../widgets/campos_formulario.dart';
import '../../widgets/dialogos.dart';

/// Abre la hoja inferior de alta/edición de cliente.
///
/// Devuelve el cliente guardado o null si se cancela.
Future<Cliente?> mostrarHojaCliente(
  BuildContext context, {
  required ClientesViewModel viewModel,
  Cliente? cliente,
}) {
  return mostrarHoja<Cliente>(
    context,
    child: FormularioClienteHoja(viewModel: viewModel, cliente: cliente),
  );
}

/// Formulario de cliente usado tanto en la pantalla Clientes como dentro del
/// formulario de turno.
class FormularioClienteHoja extends StatefulWidget {
  const FormularioClienteHoja({
    super.key,
    required this.viewModel,
    this.cliente,
  });

  final ClientesViewModel viewModel;
  final Cliente? cliente;

  @override
  State<FormularioClienteHoja> createState() => _FormularioClienteHojaState();
}

class _FormularioClienteHojaState extends State<FormularioClienteHoja> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _telefono = TextEditingController();
  final _correo = TextEditingController();
  final _focoNombre = FocusNode();
  final _focoTelefono = FocusNode();
  final _focoCorreo = FocusNode();
  Genero? _genero;

  /// True cuando ya se pueden mostrar los errores de validación (el usuario
  /// tocó un campo o intentó guardar).
  bool _mostrarErrores = false;

  static final _regexCorreo = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  static final _regexTelefono = RegExp(r'^\d{8}$');

  bool get _esEdicion => widget.cliente != null;

  @override
  void initState() {
    super.initState();
    final c = widget.cliente;
    if (c != null) {
      _nombre.text = c.nombre;
      _telefono.text = c.telefono;
      _correo.text = c.correo ?? '';
      _genero = c.genero;
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    _correo.dispose();
    _focoNombre.dispose();
    _focoTelefono.dispose();
    _focoCorreo.dispose();
    super.dispose();
  }

  String? _validarNombre(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'El nombre es obligatorio';
    if (texto.length < 3 || texto.length > 60) {
      return 'Escribe entre 3 y 60 caracteres';
    }
    return null;
  }

  String? _validarTelefono(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return 'El teléfono es obligatorio';
    if (!_regexTelefono.hasMatch(texto)) {
      return 'Debe tener exactamente 8 dígitos';
    }
    if (widget.viewModel.telefonoEnUso(
      texto,
      exceptoId: widget.cliente?.id,
    )) {
      return 'Este teléfono ya está registrado';
    }
    return null;
  }

  String? _validarCorreo(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) return null;
    if (!_regexCorreo.hasMatch(texto)) return 'Escribe un correo válido';
    return null;
  }

  void _activarErrores() {
    if (_mostrarErrores) return;
    setState(() => _mostrarErrores = true);
  }

  void _guardar() {
    _activarErrores();
    final valido = _formKey.currentState?.validate() ?? false;
    if (!valido || _genero == null) {
      if (_validarNombre(_nombre.text) != null) {
        _focoNombre.requestFocus();
      } else if (_validarTelefono(_telefono.text) != null) {
        _focoTelefono.requestFocus();
      } else if (_genero == null) {
        setState(() {});
      } else {
        _focoCorreo.requestFocus();
      }
      return;
    }

    final Cliente guardado;
    if (_esEdicion) {
      widget.viewModel.actualizar(
        widget.cliente!.id,
        nombre: _nombre.text,
        telefono: _telefono.text,
        genero: _genero!,
        correo: _correo.text,
      );
      guardado = widget.viewModel.porId(widget.cliente!.id)!;
    } else {
      guardado = widget.viewModel.agregar(
        nombre: _nombre.text,
        telefono: _telefono.text,
        genero: _genero!,
        correo: _correo.text,
      );
    }
    Navigator.of(context).pop(guardado);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final errorNombre = _mostrarErrores ? _validarNombre(_nombre.text) : null;
    final errorTelefono = _mostrarErrores
        ? _validarTelefono(_telefono.text)
        : null;
    final errorCorreo = _mostrarErrores ? _validarCorreo(_correo.text) : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _esEdicion ? 'Editar cliente' : 'Nuevo cliente',
              style: texto.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            EtiquetaCampo('Nombre', error: errorNombre != null),
            const SizedBox(height: 6),
            TextFormField(
              controller: _nombre,
              focusNode: _focoNombre,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _activarErrores(),
              onFieldSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(_focoTelefono),
              validator: _validarNombre,
              errorBuilder: construirErrorCampo,
              decoration: const InputDecoration(hintText: 'Nombre completo'),
            ),
            const SizedBox(height: 16),
            EtiquetaCampo('Teléfono', error: errorTelefono != null),
            const SizedBox(height: 6),
            TextFormField(
              controller: _telefono,
              focusNode: _focoTelefono,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              maxLength: 8,
              onChanged: (_) => _activarErrores(),
              onFieldSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(_focoCorreo),
              validator: _validarTelefono,
              errorBuilder: construirErrorCampo,
              decoration: const InputDecoration(
                hintText: '8 dígitos',
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            FormField<Genero>(
              initialValue: _genero,
              validator: (_) =>
                  _genero == null ? 'Selecciona un género' : null,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EtiquetaCampo('Género', error: field.hasError),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<Genero>(
                      showSelectedIcon: false,
                      emptySelectionAllowed: true,
                      style: ButtonStyle(
                        side: WidgetStatePropertyAll(
                          BorderSide(
                            color: field.hasError
                                ? scheme.error
                                : scheme.outline,
                            width: field.hasError ? 1.5 : 1,
                          ),
                        ),
                      ),
                      segments: const [
                        ButtonSegment(
                          value: Genero.mujer,
                          label: Text('Mujer'),
                        ),
                        ButtonSegment(
                          value: Genero.hombre,
                          label: Text('Hombre'),
                        ),
                      ],
                      selected: _genero == null ? {} : {_genero!},
                      onSelectionChanged: (seleccion) {
                        setState(() {
                          _genero = seleccion.isEmpty ? null : seleccion.first;
                        });
                        field.didChange(_genero);
                        _activarErrores();
                      },
                    ),
                  ),
                  if (field.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: MensajeErrorCampo(field.errorText!),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            EtiquetaCampo('Correo (opcional)', error: errorCorreo != null),
            const SizedBox(height: 6),
            TextFormField(
              controller: _correo,
              focusNode: _focoCorreo,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onChanged: (_) => _activarErrores(),
              onFieldSubmitted: (_) => _guardar(),
              validator: _validarCorreo,
              errorBuilder: construirErrorCampo,
              decoration: const InputDecoration(hintText: 'correo@ejemplo.com'),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _guardar,
                    child: Text(
                      _esEdicion ? 'Guardar cambios' : 'Guardar cliente',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
