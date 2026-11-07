import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'dialog_base.dart';
import 'ui.dart';

Future<Client?> showClientDialog(BuildContext context, {Client? client}) {
  return showSheet<Client>(
    context,
    (_) => _ClientDialog(client: client),
  );
}

class _ClientDialog extends StatefulWidget {
  const _ClientDialog({this.client});
  final Client? client;

  @override
  State<_ClientDialog> createState() => _ClientDialogState();
}

class _ClientDialogState extends State<_ClientDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _telefono;
  late final TextEditingController _direccion;
  late final TextEditingController _nota;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: widget.client?.nombre ?? '');
    _telefono = TextEditingController(text: widget.client?.telefono ?? '');
    _direccion = TextEditingController(text: widget.client?.direccion ?? '');
    _nota = TextEditingController(text: widget.client?.nota ?? '');
  }

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    _direccion.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final state = AppScope.of(context);
    try {
      if (widget.client == null) {
        final created = await state.createClient(
          nombre: _nombre.text,
          telefono: _telefono.text,
          direccion: _direccion.text,
          nota: _nota.text,
        );
        if (mounted) Navigator.pop(context, created);
      } else {
        final updated = Client(
          id: widget.client!.id,
          nombre: _nombre.text,
          telefono: _telefono.text,
          email: widget.client!.email,
          direccion: _direccion.text,
          nota: _nota.text,
          creadoEn: widget.client!.creadoEn,
        );
        await state.updateClient(updated);
        if (mounted) Navigator.pop(context, updated);
      }
    } on AppException catch (e) {
      if (mounted) showAppSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.client != null;
    return AppDialog(
      eyebrow: 'CLIENTES',
      title: editing ? 'Editar cliente' : 'Nuevo cliente',
      subtitle: editing
          ? 'Actualiza los datos de contacto del cliente.'
          : 'Registra al dueño del vehículo.',
      actions: [
        const DialogCancelButton(),
        DialogPrimaryButton(
          label: editing ? 'Guardar cambios' : 'Registrar cliente',
          onTap: _saving ? null : _save,
        ),
      ],
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppTextField(
              label: 'Nombre completo',
              required: true,
              controller: _nombre,
              hint: 'Ej. María Fernández',
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe el nombre' : null,
            ),
            AppTextField(
              label: 'Teléfono',
              required: true,
              controller: _telefono,
              hint: '8888-0000',
              keyboardType: TextInputType.phone,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe el teléfono' : null,
            ),
            AppTextField(
              label: 'Dirección',
              controller: _direccion,
              hint: 'Barrio, casa, señas…',
            ),
            AppTextField(
              label: 'Notas',
              controller: _nota,
              hint: 'Preferencias de contacto, observaciones…',
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }
}

Future<Vehicle?> showVehicleDialog(
  BuildContext context, {
  Vehicle? vehicle,
  int? presetClientId,
}) {
  return showSheet<Vehicle>(
    context,
    (_) => _VehicleDialog(vehicle: vehicle, presetClientId: presetClientId),
  );
}

class _VehicleDialog extends StatefulWidget {
  const _VehicleDialog({this.vehicle, this.presetClientId});
  final Vehicle? vehicle;
  final int? presetClientId;

  @override
  State<_VehicleDialog> createState() => _VehicleDialogState();
}

class _VehicleDialogState extends State<_VehicleDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _placa;
  late final TextEditingController _marca;
  late final TextEditingController _modelo;
  late final TextEditingController _anio;
  late final TextEditingController _km;
  late final TextEditingController _nota;
  int? _clientId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _placa = TextEditingController(text: widget.vehicle?.placa ?? '');
    _marca = TextEditingController(text: widget.vehicle?.marca ?? '');
    _modelo = TextEditingController(text: widget.vehicle?.modelo ?? '');
    _anio = TextEditingController(
        text: widget.vehicle?.anio.toString() ?? DateTime.now().year.toString());
    _km = TextEditingController(text: widget.vehicle?.km.toString() ?? '0');
    _nota = TextEditingController(text: widget.vehicle?.nota ?? '');
    _clientId = widget.vehicle?.clienteId ?? widget.presetClientId;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_clientId == null) {
      final clients = AppScope.of(context).clients;
      if (clients.isNotEmpty) _clientId = clients.first.id;
    }
  }

  @override
  void dispose() {
    _placa.dispose();
    _marca.dispose();
    _modelo.dispose();
    _anio.dispose();
    _km.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final state = AppScope.of(context);
    try {
      if (widget.vehicle == null) {
        final created = await state.createVehicle(
          placa: _placa.text,
          marca: _marca.text,
          modelo: _modelo.text,
          anio: int.tryParse(_anio.text) ?? DateTime.now().year,
          km: int.tryParse(_km.text) ?? 0,
          clienteId: _clientId!,
          nota: _nota.text,
        );
        if (mounted) Navigator.pop(context, created);
      } else {
        final updated = Vehicle(
          id: widget.vehicle!.id,
          placa: _placa.text,
          marca: _marca.text,
          modelo: _modelo.text,
          anio: int.tryParse(_anio.text) ?? widget.vehicle!.anio,
          km: int.tryParse(_km.text) ?? widget.vehicle!.km,
          clienteId: _clientId!,
          nota: _nota.text,
        );
        await state.updateVehicle(updated);
        if (mounted) Navigator.pop(context, updated);
      }
    } on AppException catch (e) {
      if (mounted) showAppSnack(context, e.message, error: true);
    } on Exception {
      if (mounted) {
        showAppSnack(context, 'Revisa la matrícula: debe ser única.', error: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final editing = widget.vehicle != null;
    return AppDialog(
      eyebrow: 'FLOTA',
      title: editing ? 'Editar vehículo' : 'Nuevo vehículo',
      subtitle: editing
          ? 'Actualiza los datos del vehículo.'
          : 'Agrega un vehículo al expediente del cliente.',
      actions: [
        const DialogCancelButton(),
        DialogPrimaryButton(
          label: editing ? 'Guardar cambios' : 'Registrar vehículo',
          onTap: _saving ? null : _save,
        ),
      ],
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppSelectField<Client>(
              label: 'Propietario',
              required: true,
              value: state.client(_clientId),
              items: state.clients,
              itemLabel: (c) => c.nombre,
              onChanged: (c) => setState(() => _clientId = c?.id),
              validator: (v) => v == null ? 'Selecciona un cliente' : null,
            ),
            AppTextField(
              label: 'Matrícula',
              required: true,
              controller: _placa,
              hint: 'SJ-0000',
              textCapitalization: TextCapitalization.characters,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe la matrícula' : null,
            ),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Marca',
                    required: true,
                    controller: _marca,
                    hint: 'Toyota',
                    textCapitalization: TextCapitalization.words,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    label: 'Modelo',
                    required: true,
                    controller: _modelo,
                    hint: 'Corolla',
                    textCapitalization: TextCapitalization.words,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Año',
                    required: true,
                    controller: _anio,
                    hint: '2018',
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 1950) return 'Año inválido';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    label: 'Kilometraje',
                    required: true,
                    controller: _km,
                    hint: '0',
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n < 0) return 'Km inválido';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            AppTextField(
              label: 'Notas del vehículo',
              controller: _nota,
              hint: 'Detalles, accesorios, observaciones…',
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}

Future<Part?> showPartDialog(BuildContext context, {Part? part}) {
  return showSheet<Part>(context, (_) => _PartDialog(part: part));
}

class _PartDialog extends StatefulWidget {
  const _PartDialog({this.part});
  final Part? part;

  @override
  State<_PartDialog> createState() => _PartDialogState();
}

class _PartDialogState extends State<_PartDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _codigo;
  late final TextEditingController _ubicacion;
  late final TextEditingController _stock;
  late final TextEditingController _minimo;
  late final TextEditingController _precio;
  String _categoria = kPartCategories.first;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: widget.part?.nombre ?? '');
    _codigo = TextEditingController(text: widget.part?.codigo ?? '');
    _ubicacion = TextEditingController(text: widget.part?.ubicacion ?? '');
    _stock = TextEditingController(text: widget.part?.stock.toString() ?? '0');
    _minimo = TextEditingController(text: widget.part?.stockMinimo.toString() ?? '0');
    _precio = TextEditingController(text: widget.part?.precio.toString() ?? '');
    _categoria = widget.part?.categoria ?? kPartCategories.first;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _codigo.dispose();
    _ubicacion.dispose();
    _stock.dispose();
    _minimo.dispose();
    _precio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final state = AppScope.of(context);
    try {
      if (widget.part == null) {
        final created = await state.createPart(
          nombre: _nombre.text,
          codigo: _codigo.text,
          categoria: _categoria,
          ubicacion: _ubicacion.text,
          stock: int.tryParse(_stock.text) ?? 0,
          stockMinimo: int.tryParse(_minimo.text) ?? 0,
          precio: int.tryParse(_precio.text) ?? 0,
        );
        if (mounted) Navigator.pop(context, created);
      } else {
        final updated = Part(
          id: widget.part!.id,
          nombre: _nombre.text,
          codigo: _codigo.text,
          categoria: _categoria,
          ubicacion: _ubicacion.text,
          stock: int.tryParse(_stock.text) ?? widget.part!.stock,
          stockMinimo: int.tryParse(_minimo.text) ?? widget.part!.stockMinimo,
          precio: int.tryParse(_precio.text) ?? widget.part!.precio,
        );
        await state.updatePart(updated);
        if (mounted) Navigator.pop(context, updated);
      }
    } on AppException catch (e) {
      if (mounted) showAppSnack(context, e.message, error: true);
    } on Exception {
      if (mounted) {
        showAppSnack(context, 'Revisa el código: debe ser único.', error: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.part != null;
    return AppDialog(
      eyebrow: 'ALMACÉN',
      title: editing ? 'Editar repuesto' : 'Nuevo repuesto',
      subtitle: editing
          ? 'Actualiza existencias y precios.'
          : 'Registra un artículo del inventario.',
      actions: [
        const DialogCancelButton(),
        DialogPrimaryButton(
          label: editing ? 'Guardar cambios' : 'Registrar repuesto',
          onTap: _saving ? null : _save,
        ),
      ],
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppTextField(
              label: 'Nombre del repuesto',
              required: true,
              controller: _nombre,
              hint: 'Ej. Filtro de aceite',
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe el nombre' : null,
            ),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Código',
                    required: true,
                    controller: _codigo,
                    hint: 'FIL-ACE-01',
                    textCapitalization: TextCapitalization.characters,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    label: 'Ubicación',
                    required: true,
                    controller: _ubicacion,
                    hint: 'Estante A1',
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  ),
                ),
              ],
            ),
            AppSelectField<String>(
              label: 'Categoría',
              required: true,
              value: _categoria,
              items: kPartCategories,
              itemLabel: (c) => c,
              onChanged: (c) => setState(() => _categoria = c ?? _categoria),
            ),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Existencias',
                    required: true,
                    controller: _stock,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) => int.tryParse(v ?? '') == null ? 'Inválido' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    label: 'Stock mínimo',
                    required: true,
                    controller: _minimo,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) => int.tryParse(v ?? '') == null ? 'Inválido' : null,
                  ),
                ),
              ],
            ),
            AppTextField(
              label: 'Precio de venta',
              required: true,
              controller: _precio,
              hint: '00000',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              suffix: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  widthFactor: 1,
                  child: Text('\$', style: inter(14, color: C.muted)),
                ),
              ),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n <= 0) return 'Precio inválido';
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}

Future<Mechanic?> showMechanicDialog(BuildContext context, {Mechanic? mechanic}) {
  return showSheet<Mechanic>(context, (_) => _MechanicDialog(mechanic: mechanic));
}

class _MechanicDialog extends StatefulWidget {
  const _MechanicDialog({this.mechanic});
  final Mechanic? mechanic;

  @override
  State<_MechanicDialog> createState() => _MechanicDialogState();
}

class _MechanicDialogState extends State<_MechanicDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _especialidad;
  late final TextEditingController _telefono;
  late final TextEditingController _nota;
  late String _color;
  bool _saving = false;

  static const _colors = ['red', 'blue', 'green', 'purple', 'amber'];

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: widget.mechanic?.nombre ?? '');
    _especialidad =
        TextEditingController(text: widget.mechanic?.especialidad ?? '');
    _telefono = TextEditingController(text: widget.mechanic?.telefono ?? '');
    _nota = TextEditingController(text: widget.mechanic?.nota ?? '');
    _color = widget.mechanic?.color ?? 'red';
  }

  @override
  void dispose() {
    _nombre.dispose();
    _especialidad.dispose();
    _telefono.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final state = AppScope.of(context);
    try {
      if (widget.mechanic == null) {
        final created = await state.createMechanic(
          nombre: _nombre.text,
          especialidad: _especialidad.text,
          telefono: _telefono.text,
          color: _color,
          nota: _nota.text,
        );
        if (mounted) Navigator.pop(context, created);
      } else {
        final updated = Mechanic(
          id: widget.mechanic!.id,
          nombre: _nombre.text,
          especialidad: _especialidad.text,
          telefono: _telefono.text,
          color: _color,
          nota: _nota.text,
        );
        await state.updateMechanic(updated);
        if (mounted) Navigator.pop(context, updated);
      }
    } on AppException catch (e) {
      if (mounted) showAppSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.mechanic != null;
    return AppDialog(
      eyebrow: 'EQUIPO',
      title: editing ? 'Editar mecánico' : 'Nuevo mecánico',
      subtitle: editing
          ? 'Actualiza los datos del integrante.'
          : 'Agrega un integrante al equipo del taller.',
      actions: [
        const DialogCancelButton(),
        DialogPrimaryButton(
          label: editing ? 'Guardar cambios' : 'Registrar mecánico',
          onTap: _saving ? null : _save,
        ),
      ],
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              label: 'Nombre completo',
              required: true,
              controller: _nombre,
              hint: 'Ej. Luis Ramírez',
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe el nombre' : null,
            ),
            AppTextField(
              label: 'Especialidad',
              required: true,
              controller: _especialidad,
              hint: 'Motor y transmisión',
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe la especialidad' : null,
            ),
            AppTextField(
              label: 'Teléfono',
              required: true,
              controller: _telefono,
              hint: '7000-0000',
              keyboardType: TextInputType.phone,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe el teléfono' : null,
            ),
            const FieldLabel(label: 'Color del equipo'),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final color in _colors)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: GestureDetector(
                      onTap: () => setState(() => _color = color),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: mechanicColor(color),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: _color == color ? C.ink : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: _color == color
                            ? const Icon(Icons.check_rounded,
                                size: 16, color: Colors.white)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Notas',
              controller: _nota,
              hint: 'Experiencia, turnos, observaciones…',
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}
