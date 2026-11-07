import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'dialog_base.dart';
import 'ui.dart';

Future<ServiceOrder?> showNewOrderDialog(
  BuildContext context, {
  ServiceOrder? order,
  int? presetClientId,
  int? presetVehicleId,
}) {
  return showSheet<ServiceOrder>(
    context,
    (_) => _NewOrderDialog(
      order: order,
      presetClientId: presetClientId,
      presetVehicleId: presetVehicleId,
    ),
  );
}

class _NewOrderDialog extends StatefulWidget {
  const _NewOrderDialog({this.order, this.presetClientId, this.presetVehicleId});
  final ServiceOrder? order;
  final int? presetClientId;
  final int? presetVehicleId;

  @override
  State<_NewOrderDialog> createState() => _NewOrderDialogState();
}

class _NewOrderDialogState extends State<_NewOrderDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _km;
  late final TextEditingController _problema;
  late final TextEditingController _diagnostico;
  late final TextEditingController _nota;
  late final TextEditingController _folio;
  int? _clientId;
  int? _vehicleId;
  int? _mechanicId;
  Priority _priority = Priority.media;
  late DateTime _ingreso;
  DateTime? _estimada;
  bool _saving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final state = AppScope.of(context);
    final order = widget.order;
    _clientId = order?.clienteId ?? widget.presetClientId;
    if (_clientId == null && state.clients.isNotEmpty) {
      _clientId = state.clients.first.id;
    }
    _vehicleId = order?.vehiculoId ?? widget.presetVehicleId;
    if (_vehicleId == null && _clientId != null) {
      final vehicles = state.vehiclesOfClient(_clientId!);
      if (vehicles.isNotEmpty) _vehicleId = vehicles.first.id;
    }
    _mechanicId = order?.mecanicoId ??
        (state.mechanics.isNotEmpty ? state.mechanics.first.id : null);
    _priority = order?.prioridad ?? Priority.media;
    _ingreso = order?.fechaIngreso ?? state.now;
    _estimada = order?.fechaEstimada ??
        DateTime(state.now.year, state.now.month, state.now.day + 4);
    _km = TextEditingController(
        text: (order?.kmEntrada ?? state.vehicle(_vehicleId)?.km ?? 0)
            .toString());
    _problema = TextEditingController(text: order?.problema ?? '');
    _diagnostico = TextEditingController(text: order?.diagnostico ?? '');
    _nota = TextEditingController(text: order?.nota ?? '');
    _folio = TextEditingController(text: order?.folio ?? state.nextFolio());
  }

  @override
  void dispose() {
    _km.dispose();
    _problema.dispose();
    _diagnostico.dispose();
    _nota.dispose();
    _folio.dispose();
    super.dispose();
  }

  void _changeClient(Client? client) {
    final state = AppScope.of(context);
    final clientId = client?.id;
    final vehicles = clientId == null ? <Vehicle>[] : state.vehiclesOfClient(clientId);
    setState(() {
      _clientId = clientId;
      _vehicleId = vehicles.isEmpty ? null : vehicles.first.id;
      final v = state.vehicle(_vehicleId);
      if (v != null) _km.text = v.km.toString();
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_vehicleId == null) {
      showAppSnack(context, 'Selecciona un vehículo.', error: true);
      return;
    }
    setState(() => _saving = true);
    final state = AppScope.of(context);
    try {
      if (widget.order == null) {
        final created = await state.createOrder(
          clienteId: _clientId!,
          vehiculoId: _vehicleId!,
          mecanicoId: _mechanicId!,
          prioridad: _priority,
          fechaIngreso: _ingreso,
          fechaEstimada: _estimada,
          kmEntrada: int.tryParse(_km.text) ?? 0,
          problema: _problema.text,
          diagnostico: _diagnostico.text,
          nota: _nota.text,
          folio: _folio.text,
        );
        if (mounted) Navigator.pop(context, created);
      } else {
        await state.updateOrder(
          order: widget.order!,
          mecanicoId: _mechanicId!,
          prioridad: _priority,
          fechaEstimada: _estimada,
          problema: _problema.text,
          diagnostico: _diagnostico.text,
          nota: _nota.text,
          kmEntrada: int.tryParse(_km.text) ?? widget.order!.kmEntrada,
        );
        if (mounted) {
          Navigator.pop(
            context,
            state.orders.firstWhere((o) => o.id == widget.order!.id),
          );
        }
      }
    } on AppException catch (e) {
      if (mounted) showAppSnack(context, e.message, error: true);
    } on Exception {
      if (mounted) {
        showAppSnack(context, 'No se pudo guardar la orden. Revisa el folio.',
            error: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final editing = widget.order != null;
    final vehicles =
        _clientId == null ? <Vehicle>[] : state.vehiclesOfClient(_clientId!);
    return AppDialog(
      eyebrow: 'RECEPCIÓN',
      title: editing ? 'Editar orden de servicio' : 'Nueva orden de servicio',
      subtitle: editing
          ? 'Actualiza los datos de la orden.'
          : 'Registra el ingreso del vehículo y asigna el trabajo.',
      actions: [
        const DialogCancelButton(),
        DialogPrimaryButton(
          label: editing ? 'Guardar cambios' : 'Crear orden',
          onTap: _saving ? null : _save,
        ),
      ],
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppSelectField<Client>(
              label: 'Cliente',
              required: true,
              value: state.client(_clientId),
              items: state.clients,
              itemLabel: (c) => c.nombre,
              onChanged: _changeClient,
              validator: (v) => v == null ? 'Selecciona un cliente' : null,
            ),
            AppSelectField<Vehicle>(
              label: 'Vehículo',
              required: true,
              value: state.vehicle(_vehicleId),
              items: vehicles,
              itemLabel: (v) => '${v.placa} · ${v.marca} ${v.modelo} · ${v.anio}',
              onChanged: (v) {
                setState(() {
                  _vehicleId = v?.id;
                  if (v != null) _km.text = v.km.toString();
                });
              },
              validator: (v) => v == null ? 'Selecciona un vehículo' : null,
            ),
            AppSelectField<Mechanic>(
              label: 'Mecánico asignado',
              required: true,
              value: state.mechanic(_mechanicId),
              items: state.mechanics,
              itemLabel: (m) => '${m.nombre} · ${m.especialidad}',
              onChanged: (m) => setState(() => _mechanicId = m?.id),
              validator: (v) => v == null ? 'Selecciona un mecánico' : null,
            ),
            AppSelectField<Priority>(
              label: 'Prioridad',
              required: true,
              value: _priority,
              items: Priority.values,
              itemLabel: (p) => p.label,
              onChanged: (p) => setState(() => _priority = p ?? _priority),
            ),
            AppDateField(
              label: 'Fecha de entrada',
              required: true,
              value: _ingreso,
              onChanged: (d) => setState(() => _ingreso = d),
            ),
            AppDateField(
              label: 'Fecha estimada',
              value: _estimada,
              onChanged: (d) => setState(() => _estimada = d),
            ),
            AppTextField(
              label: 'Kilometraje de entrada',
              controller: _km,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            AppTextField(
              label: 'Folio',
              required: true,
              controller: _folio,
              enabled: !editing,
              hint: 'ORD-2026-015',
              textCapitalization: TextCapitalization.characters,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe el folio' : null,
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 13),
              child: Text('Se genera automáticamente, puedes editarlo.',
                  style: inter(10.5, color: C.muted)),
            ),
            AppTextField(
              label: 'Problema reportado por el cliente',
              required: true,
              controller: _problema,
              hint: 'Describe el motivo de la visita…',
              maxLines: 3,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Describe el problema' : null,
            ),
            AppTextField(
              label: 'Diagnóstico',
              controller: _diagnostico,
              hint: 'Hallazgos del mecánico…',
              maxLines: 3,
            ),
            AppTextField(
              label: 'Notas internas',
              controller: _nota,
              hint: 'Indicaciones para el equipo…',
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool> showPaymentDialog(BuildContext context, ServiceOrder order) async {
  final result = await showSheet<bool>(
    context,
    (_) => _PaymentDialog(order: order),
  );
  return result ?? false;
}

class _PaymentDialog extends StatefulWidget {
  const _PaymentDialog({required this.order});
  final ServiceOrder order;

  @override
  State<_PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<_PaymentDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _monto;
  late final TextEditingController _nota;
  PaymentMethod _method = PaymentMethod.efectivo;
  late DateTime _fecha;
  bool _saving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final state = AppScope.of(context);
    _monto = TextEditingController(
        text: state.balanceOf(widget.order).toString());
    _nota = TextEditingController();
    _fecha = state.now;
  }

  @override
  void dispose() {
    _monto.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final state = AppScope.of(context);
    try {
      await state.addPayment(
        order: widget.order,
        monto: int.parse(_monto.text),
        metodo: _method,
        fecha: _fecha,
        nota: _nota.text,
      );
      if (mounted) Navigator.pop(context, true);
    } on AppException catch (e) {
      if (mounted) showAppSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final total = state.totalOf(widget.order);
    final paid = state.paidOf(widget.order);
    final balance = state.balanceOf(widget.order);
    return AppDialog(
      eyebrow: 'PAGOS',
      title: 'Registrar pago',
      subtitle: '${widget.order.folio} · ${state.client(widget.order.clienteId)?.nombre ?? ''}',
      actions: [
        const DialogCancelButton(),
        DialogPrimaryButton(
          label: 'Registrar pago',
          onTap: _saving ? null : _save,
        ),
      ],
      child: Form(
        key: _form,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 13),
              decoration: BoxDecoration(
                color: C.surface3,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: C.line),
              ),
              child: Column(
                children: [
                  _row('Total de la orden', money(total)),
                  const SizedBox(height: 5),
                  _row('Pagado', money(paid), valueColor: C.green),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 7),
                    child: Divider(height: 1, color: C.line),
                  ),
                  _row('Saldo pendiente', money(balance),
                      valueColor: C.red, bold: true),
                ],
              ),
            ),
            AppTextField(
              label: 'Monto',
              required: true,
              controller: _monto,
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
                if (n == null || n <= 0) return 'Monto inválido';
                if (n > balance) return 'Máximo ${money(balance)}';
                return null;
              },
            ),
            AppSegmented<PaymentMethod>(
              label: 'Método de pago',
              values: PaymentMethod.values,
              value: _method,
              itemLabel: (m) => m.label,
              onChanged: (m) => setState(() => _method = m),
            ),
            AppDateField(
              label: 'Fecha del pago',
              value: _fecha,
              onChanged: (d) => setState(() => _fecha = d),
            ),
            AppTextField(
              label: 'Nota',
              controller: _nota,
              hint: 'Abono inicial, liquidación…',
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value,
      {Color valueColor = C.ink, bool bold = false}) {
    return Row(
      children: [
        Expanded(child: Text(label, style: inter(11.5, color: C.muted))),
        Text(value,
            style: inter(12,
                weight: bold ? FontWeight.w700 : FontWeight.w600,
                color: valueColor)),
      ],
    );
  }
}

Future<bool> showAddLaborDialog(BuildContext context, ServiceOrder order) async {
  final result = await showSheet<bool>(
    context,
    (_) => _AddLaborDialog(order: order),
  );
  return result ?? false;
}

class _AddLaborDialog extends StatefulWidget {
  const _AddLaborDialog({required this.order});
  final ServiceOrder order;

  @override
  State<_AddLaborDialog> createState() => _AddLaborDialogState();
}

class _AddLaborDialogState extends State<_AddLaborDialog> {
  final _form = GlobalKey<FormState>();
  final _desc = TextEditingController();
  final _qty = TextEditingController(text: '1');
  final _price = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _desc.dispose();
    _qty.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final state = AppScope.of(context);
    try {
      await state.addLabor(
        order: widget.order,
        descripcion: _desc.text,
        cantidad: int.parse(_qty.text),
        precioUnitario: int.parse(_price.text),
      );
      if (mounted) Navigator.pop(context, true);
    } on AppException catch (e) {
      if (mounted) showAppSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      eyebrow: 'MANO DE OBRA',
      title: 'Agregar trabajo',
      subtitle: '${widget.order.folio} · Registra un trabajo realizado.',
      actions: [
        const DialogCancelButton(),
        DialogPrimaryButton(
          label: 'Agregar trabajo',
          icon: Icons.add_rounded,
          onTap: _saving ? null : _save,
        ),
      ],
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppTextField(
              label: 'Descripción del trabajo',
              required: true,
              controller: _desc,
              hint: 'Ej. Cambio de bomba de combustible',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Describe el trabajo' : null,
            ),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Cantidad',
                    required: true,
                    controller: _qty,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return (n == null || n <= 0) ? 'Inválida' : null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    label: 'Precio unitario',
                    required: true,
                    controller: _price,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return (n == null || n <= 0) ? 'Inválido' : null;
                    },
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

Future<bool> showAddPartDialog(BuildContext context, ServiceOrder order) async {
  final result = await showSheet<bool>(
    context,
    (_) => _AddPartDialog(order: order),
  );
  return result ?? false;
}

class _AddPartDialog extends StatefulWidget {
  const _AddPartDialog({required this.order});
  final ServiceOrder order;

  @override
  State<_AddPartDialog> createState() => _AddPartDialogState();
}

class _AddPartDialogState extends State<_AddPartDialog> {
  final _form = GlobalKey<FormState>();
  final _qty = TextEditingController(text: '1');
  Part? _part;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_part == null) {
      final parts = AppScope.of(context).parts;
      _part = parts.isEmpty ? null : parts.first;
    }
  }

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _part == null) return;
    setState(() => _saving = true);
    final state = AppScope.of(context);
    try {
      await state.addPartToOrder(
        order: widget.order,
        part: _part!,
        cantidad: int.parse(_qty.text),
      );
      if (mounted) Navigator.pop(context, true);
    } on AppException catch (e) {
      if (mounted) showAppSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final qty = int.tryParse(_qty.text) ?? 0;
    final subtotal = (_part?.precio ?? 0) * qty;
    return AppDialog(
      eyebrow: 'INVENTARIO',
      title: 'Agregar repuesto',
      subtitle: '${widget.order.folio} · Descuenta existencias del almacén.',
      actions: [
        const DialogCancelButton(),
        DialogPrimaryButton(
          label: 'Agregar repuesto',
          icon: Icons.add_rounded,
          onTap: _saving ? null : _save,
        ),
      ],
      child: Form(
        key: _form,
        child: Column(
          children: [
            AppSelectField<Part>(
              label: 'Repuesto',
              required: true,
              value: _part,
              items: state.parts,
              itemLabel: (p) => '${p.nombre} · stock ${p.stock}',
              onChanged: (p) => setState(() => _part = p),
              validator: (v) => v == null ? 'Selecciona un repuesto' : null,
            ),
            AppTextField(
              label: 'Cantidad',
              required: true,
              controller: _qty,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n <= 0) return 'Cantidad inválida';
                if (_part != null && n > _part!.stock) {
                  return 'Solo hay ${_part!.stock} unidades';
                }
                return null;
              },
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.surface3,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: C.line),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _part == null
                          ? 'Selecciona un repuesto'
                          : '${money(_part!.precio)} × $qty',
                      style: inter(11.5, color: C.muted),
                    ),
                  ),
                  Text(money(subtotal),
                      style: barlow(20, weight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showReceiptDialog(BuildContext context, ServiceOrder order) async {
  await showSheet<void>(
    context,
    (_) => _ReceiptDialog(order: order),
  );
}

class _ReceiptDialog extends StatelessWidget {
  const _ReceiptDialog({required this.order});
  final ServiceOrder order;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final client = state.client(order.clienteId);
    final vehicle = state.vehicle(order.vehiculoId);
    final items = state.itemsOfOrder(order.id);
    final total = state.totalOf(order);
    final paid = state.paidOf(order);
    final balance = state.balanceOf(order);
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 28),
      backgroundColor: C.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height - 56,
          maxWidth: 430,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('VISTA DE IMPRESIÓN',
                            style: inter(9.5,
                                weight: FontWeight.w700,
                                color: C.red,
                                letterSpacing: 1.4)),
                        const SizedBox(height: 4),
                        Text('Recibo de servicio',
                            style: barlow(24, weight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: C.line),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: C.line),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: C.red,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text('EP',
                                style: barlow(15,
                                    weight: FontWeight.w800, color: Colors.white)),
                          ),
                          const SizedBox(width: 9),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('EL PISTÓN',
                                  style: barlow(17, weight: FontWeight.w800)),
                              Text('Taller automotriz',
                                  style: inter(9, color: C.muted)),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(order.folio,
                                  style: inter(10.5, weight: FontWeight.w700)),
                              Text(dateMedium(order.fechaIngreso),
                                  style: inter(9, color: C.muted)),
                            ],
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: C.line),
                      ),
                      _line('Cliente', client?.nombre ?? '—'),
                      _line('Vehículo',
                          '${vehicle?.placa ?? ''} · ${vehicle?.descripcion ?? ''}'),
                      _line('Mecánico',
                          state.mechanic(order.mecanicoId)?.nombre ?? '—'),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(height: 1, color: C.line),
                      ),
                      ...items.map(
                        (i) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  i.cantidad > 1
                                      ? '${i.cantidad} × ${i.descripcion}'
                                      : i.descripcion,
                                  style: inter(10.5),
                                ),
                              ),
                              Text(money(i.subtotal),
                                  style: inter(10.5, weight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(height: 1, color: C.line),
                      ),
                      _line('Total', money(total), bold: true),
                      _line('Pagado', money(paid), valueColor: C.green),
                      _line('Saldo', money(balance), valueColor: C.red, bold: true),
                      const SizedBox(height: 12),
                      Center(
                        child: Text('Gracias por confiar en El Pistón',
                            style: inter(9, color: C.muted)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Divider(height: 1, color: C.line),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [
                  const Expanded(child: SizedBox()),
                  DialogCancelButton(label: 'Cerrar'),
                  const SizedBox(width: 8),
                  DialogPrimaryButton(
                    label: 'Imprimir',
                    icon: Icons.print_outlined,
                    onTap: () {
                      Navigator.pop(context);
                      showAppSnack(context, 'Recibo listo para imprimir.');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(
    String label,
    String value, {
    bool bold = false,
    Color valueColor = C.ink,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: inter(10, color: C.muted))),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: inter(10.5,
                  weight: bold ? FontWeight.w700 : FontWeight.w600,
                  color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}
