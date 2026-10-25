import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../data/app_store.dart';
import '../../data/turco_scope.dart';
import '../../models/cliente.dart';
import '../../models/datos_iniciales.dart';
import '../../models/enums.dart';
import '../../models/estilista.dart';
import '../../theme/app_theme.dart';
import '../../utils/formato.dart';
import '../../viewmodels/clientes_viewmodel.dart';
import '../../viewmodels/formulario_turno_viewmodel.dart';
import '../../widgets/avatar_inicial.dart';
import '../../widgets/campos_formulario.dart';
import '../../widgets/dialogos.dart';
import '../clientes/formulario_cliente.dart';

/// RF3 · Formulario de alta y edición de turnos.
class FormularioTurnoScreen extends StatefulWidget {
  const FormularioTurnoScreen({super.key, this.turnoId, this.iniciales});

  /// Identificador cuando se edita un turno existente.
  final String? turnoId;

  /// Datos iniciales enviados desde otras pantallas mediante `extra`.
  final DatosInicialesTurno? iniciales;

  @override
  State<FormularioTurnoScreen> createState() => _FormularioTurnoScreenState();
}

class _FormularioTurnoScreenState extends State<FormularioTurnoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clienteCtrl = TextEditingController();
  final _estilistaCtrl = TextEditingController();
  final _fechaCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();
  final _focoCliente = FocusNode();
  final _focoEstilista = FocusNode();
  final _focoFecha = FocusNode();
  final _focoNotas = FocusNode();

  AppStore? _store;
  FormularioTurnoViewModel? _vm;
  bool _permitirSalida = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = TurcoScope.of(context);
    if (!identical(store, _store)) {
      _vm?.dispose();
      _store = store;
      final turno = widget.turnoId == null
          ? null
          : store.turnoPorId(widget.turnoId!);
      _vm = FormularioTurnoViewModel(
        store,
        turnoId: widget.turnoId,
        turnoInicial: turno,
        iniciales: widget.iniciales,
      );
      _sincronizarCampos();
    }
  }

  @override
  void dispose() {
    _vm?.dispose();
    _clienteCtrl.dispose();
    _estilistaCtrl.dispose();
    _fechaCtrl.dispose();
    _notasCtrl.dispose();
    _focoCliente.dispose();
    _focoEstilista.dispose();
    _focoFecha.dispose();
    _focoNotas.dispose();
    super.dispose();
  }

  void _sincronizarCampos() {
    final vm = _vm!;
    _clienteCtrl.text = vm.cliente?.nombre ?? '';
    _estilistaCtrl.text = vm.estilistaId == null
        ? ''
        : _store!.estilistaPorId(vm.estilistaId!)?.nombre ?? '';
    _fechaCtrl.text = vm.fecha == null ? '' : Formato.fechaLarga(vm.fecha!);
    if (_notasCtrl.text != vm.notas) _notasCtrl.text = vm.notas;
  }

  /// Vuelve a validar el formulario si ya se intentó guardar, para que los
  /// mensajes de error desaparezcan al corregir los campos.
  void _revalidar() {
    if (_vm?.intentoGuardar ?? false) {
      _formKey.currentState?.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = _vm!;
    final turnoInexistente = widget.turnoId != null && vm.turnoId == null;
    return PopScope(
      canPop: _permitirSalida || !vm.hayCambios,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmarSalida();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: _intentarSalir,
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Volver',
          ),
          title: Text(vm.esEdicion ? 'Editar turno' : 'Nuevo turno'),
        ),
        body: turnoInexistente
            ? _turnoInexistente(context)
            : SafeArea(
                top: false,
                child: ListenableBuilder(
                  listenable: vm,
                  builder: (context, _) => Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      children: [
                        _campoCliente(context, vm),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => _crearCliente(context, vm),
                            icon: const Icon(Icons.person_add_alt_1),
                            label: const Text('Crear cliente nuevo'),
                          ),
                        ),
                        const SizedBox(height: 4),
                        _filtroPublico(context, vm),
                        const SizedBox(height: 16),
                        _servicios(context, vm),
                        const SizedBox(height: 18),
                        _campoEstilista(context, vm),
                        const SizedBox(height: 18),
                        _campoFecha(context, vm),
                        const SizedBox(height: 20),
                        _horas(context, vm),
                        const SizedBox(height: 20),
                        _notas(context, vm),
                      ],
                    ),
                  ),
                ),
              ),
        bottomNavigationBar: turnoInexistente
            ? null
            : SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                  child: ListenableBuilder(
                    listenable: vm,
                    builder: (context, _) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _resumen(context, vm),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _intentarSalir,
                                child: const Text('Cancelar'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => _guardar(context, vm),
                                icon: const Icon(Icons.check, size: 20),
                                label: const Text('Guardar turno'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  // --------------------------------------------------------------- secciones

  Widget _campoCliente(BuildContext context, FormularioTurnoViewModel vm) {
    final scheme = Theme.of(context).colorScheme;
    // Mientras no se elija cliente, el campo queda enmarcado en rojo.
    final pendiente = vm.clienteId == null;
    final error = vm.intentoGuardar ? vm.errorCliente : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EtiquetaCampo('Cliente', error: pendiente || error != null),
        const SizedBox(height: 6),
        TextFormField(
          controller: _clienteCtrl,
          focusNode: _focoCliente,
          readOnly: true,
          showCursor: false,
          onTap: () => _elegirCliente(context, vm),
          validator: (_) => vm.errorCliente,
          errorBuilder: construirErrorCampo,
          decoration: InputDecoration(
            hintText: 'Selecciona un cliente',
            prefixIcon: const Icon(Icons.person_outline),
            suffixIcon: const Icon(Icons.expand_more),
            enabledBorder: pendiente ? bordePendiente(scheme.error) : null,
          ),
        ),
      ],
    );
  }

  Widget _filtroPublico(BuildContext context, FormularioTurnoViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Servicios para',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<Publico?>(
            segments: const [
              ButtonSegment(value: null, label: Text('Todos')),
              ButtonSegment(value: Publico.mujeres, label: Text('Mujeres')),
              ButtonSegment(value: Publico.hombres, label: Text('Hombres')),
            ],
            selected: {vm.filtroPublico},
            onSelectionChanged: (seleccion) =>
                vm.setFiltroPublico(seleccion.first),
          ),
        ),
      ],
    );
  }

  Widget _servicios(BuildContext context, FormularioTurnoViewModel vm) {
    final texto = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final grupos = vm.serviciosPorCategoria;
    return FormField<List<String>>(
      validator: (_) => vm.errorServicios,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Servicios',
            style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (grupos.isEmpty)
            Text(
              'No hay servicios para este público.',
              style: texto.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          for (final entrada in grupos.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 6),
              child: Text(
                entrada.key.etiqueta.toUpperCase(),
                style: texto.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final servicio in entrada.value)
                  FilterChip(
                    label: Text(servicio.nombre),
                    selected: vm.estaSeleccionado(servicio.id),
                    onSelected: (_) {
                      vm.toggleServicio(servicio.id);
                      _sincronizarCampos();
                      if (vm.aviso != null) {
                        mostrarSnack(context, vm.aviso!);
                        vm.descartarAviso();
                      }
                      _revalidar();
                    },
                  ),
              ],
            ),
          ],
          if (field.hasError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: MensajeErrorCampo(field.errorText!),
            ),
        ],
      ),
    );
  }

  Widget _campoEstilista(BuildContext context, FormularioTurnoViewModel vm) {
    final scheme = Theme.of(context).colorScheme;
    final sinServicios = vm.serviciosElegidos.isEmpty;
    final sinEstilistas = vm.estilistasDisponibles.isEmpty;
    final hint = sinServicios
        ? 'Primero elige los servicios'
        : sinEstilistas
        ? 'No hay estilista disponible'
        : 'Selecciona un estilista';
    // Mientras no se elija estilista, el campo queda enmarcado en rojo.
    final pendiente = vm.estilistaId == null;
    final error = vm.intentoGuardar ? vm.errorEstilista : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EtiquetaCampo('Estilista', error: pendiente || error != null),
        const SizedBox(height: 6),
        TextFormField(
          controller: _estilistaCtrl,
          focusNode: _focoEstilista,
          readOnly: true,
          showCursor: false,
          onTap: sinServicios || sinEstilistas
              ? () => mostrarSnack(
                  context,
                  sinServicios
                      ? 'Elige al menos un servicio para ver los estilistas'
                      : 'Ningún estilista realiza todos los servicios elegidos',
                )
              : () => _elegirEstilista(context, vm),
          validator: (_) => vm.errorEstilista,
          errorBuilder: construirErrorCampo,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(Icons.content_cut),
            suffixIcon: const Icon(Icons.expand_more),
            enabledBorder: pendiente ? bordePendiente(scheme.error) : null,
          ),
        ),
      ],
    );
  }

  Widget _campoFecha(BuildContext context, FormularioTurnoViewModel vm) {
    final scheme = Theme.of(context).colorScheme;
    // Mientras no se elija fecha, el campo queda enmarcado en rojo.
    final pendiente = vm.fecha == null;
    final error = vm.intentoGuardar ? vm.errorFecha : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EtiquetaCampo('Fecha', error: pendiente || error != null),
        const SizedBox(height: 6),
        TextFormField(
          controller: _fechaCtrl,
          focusNode: _focoFecha,
          readOnly: true,
          showCursor: false,
          onTap: () => _elegirFecha(context, vm),
          validator: (_) => vm.errorFecha,
          errorBuilder: construirErrorCampo,
          decoration: InputDecoration(
            hintText: 'Selecciona una fecha',
            prefixIcon: const Icon(Icons.calendar_today_outlined),
            suffixIcon: const Icon(Icons.expand_more),
            enabledBorder: pendiente ? bordePendiente(scheme.error) : null,
          ),
        ),
      ],
    );
  }

  Widget _horas(BuildContext context, FormularioTurnoViewModel vm) {
    final scheme = Theme.of(context).colorScheme;
    final colores = context.turco;
    final texto = Theme.of(context).textTheme;
    final requiereDatos =
        vm.serviciosElegidos.isEmpty || vm.estilistaId == null || vm.fecha == null;
    final franjas = requiereDatos ? const [] : vm.franjas;
    final hayLibres = franjas.any((f) => f.disponible);
    final mostrarError = vm.intentoGuardar && vm.errorHora != null;
    // Mientras no se elija hora, las franjas disponibles quedan enmarcadas en
    // rojo para señalar lo que queda por rellenar.
    final faltaHora = vm.hora == null;

    return FormField<DateTime>(
      validator: (_) => vm.errorHora,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hora de inicio',
            style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _Leyenda(
                color: scheme.surfaceContainerLowest,
                borde: scheme.outline,
                etiqueta: 'Libre',
              ),
              _Leyenda(
                color: scheme.surfaceContainerHighest,
                etiqueta: 'No disponible',
              ),
              _Leyenda(color: scheme.primary, etiqueta: 'Elegida'),
            ],
          ),
          const SizedBox(height: 10),
          if (requiereDatos)
            Panel(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Elige los servicios, el estilista y la fecha para ver las franjas disponibles.',
                      style: texto.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (franjas.isEmpty)
            Text(
              'No hay franjas para esta fecha.',
              style: texto.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: franjas.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.9,
              ),
              itemBuilder: (context, index) {
                final franja = franjas[index];
                final seleccionada = vm.hora == franja.inicio;
                final disponible = franja.disponible;
                // Cuando falta la hora, las franjas que se pueden elegir se
                // enmarcan en rojo para señalar lo que queda por rellenar.
                final sinElegir = faltaHora && disponible && !seleccionada;
                final borde = sinElegir
                    ? scheme.error
                    : seleccionada
                    ? scheme.primary
                    : disponible
                    ? scheme.outline
                    : Colors.transparent;
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: disponible
                      ? () {
                          vm.setHora(franja.inicio);
                          field.didChange(franja.inicio);
                          _revalidar();
                        }
                      : null,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: seleccionada
                          ? scheme.primary
                          : disponible
                          ? Colors.transparent
                          : scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: borde,
                        width: sinElegir ? 2 : (disponible || seleccionada ? 1 : 0),
                      ),
                    ),
                    child: Text(
                      Formato.hora(franja.inicio),
                      style: texto.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: seleccionada
                            ? scheme.onPrimary
                            : disponible
                            ? scheme.onSurface
                            : scheme.outline,
                      ),
                    ),
                  ),
                );
              },
            ),
          if (!requiereDatos && franjas.isNotEmpty && !hayLibres)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'No quedan horarios libres para esta combinación. Prueba con otro estilista o día.',
                style: texto.bodyMedium?.copyWith(color: colores.estadoCanceladoTexto),
              ),
            ),
          if (mostrarError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: MensajeErrorCampo(vm.errorHora!),
            ),
        ],
      ),
    );
  }

  Widget _notas(BuildContext context, FormularioTurnoViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EtiquetaCampo('Notas (opcional)'),
        const SizedBox(height: 6),
        TextFormField(
          controller: _notasCtrl,
          focusNode: _focoNotas,
          maxLines: 4,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.newline,
          inputFormatters: [LengthLimitingTextInputFormatter(500)],
          onChanged: vm.setNotas,
          validator: (valor) =>
              (valor ?? '').length > 500 ? 'Máximo 500 caracteres' : null,
          errorBuilder: construirErrorCampo,
          decoration: const InputDecoration(
            hintText: 'Preferencias del cliente, indicaciones...',
          ),
        ),
      ],
    );
  }

  Widget _resumen(BuildContext context, FormularioTurnoViewModel vm) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final estilo = texto.bodySmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 19,
                  color: scheme.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    Formato.duracion(vm.duracion),
                    style: estilo,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.flag_outlined,
                  size: 19,
                  color: scheme.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Fin ${vm.fin == null ? '—' : Formato.hora(vm.fin!)}',
                    style: estilo,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.payments_outlined,
                  size: 19,
                  color: scheme.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    Formato.moneda(vm.precio),
                    style: estilo?.copyWith(fontWeight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ acciones

  Future<void> _elegirCliente(
    BuildContext context,
    FormularioTurnoViewModel vm,
  ) async {
    final clientesVm = ClientesViewModel(_store!);
    final cliente = await showModalBottomSheet<Cliente>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _SelectorClienteHoja(
        viewModel: clientesVm,
        seleccionadoId: vm.clienteId,
      ),
    );
    clientesVm.dispose();
    if (cliente == null || !mounted) return;
    vm.setCliente(cliente.id);
    _sincronizarCampos();
    _revalidar();
  }

  Future<void> _crearCliente(
    BuildContext context,
    FormularioTurnoViewModel vm,
  ) async {
    final clientesVm = ClientesViewModel(_store!);
    final nuevo = await mostrarHojaCliente(context, viewModel: clientesVm);
    clientesVm.dispose();
    if (nuevo == null || !mounted) return;
    vm.setCliente(nuevo.id);
    _sincronizarCampos();
    _revalidar();
  }

  Future<void> _elegirEstilista(
    BuildContext context,
    FormularioTurnoViewModel vm,
  ) async {
    final elegido = await showModalBottomSheet<Estilista>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _SelectorEstilistaHoja(
        estilistas: vm.estilistasDisponibles,
        seleccionadoId: vm.estilistaId,
      ),
    );
    if (elegido == null || !mounted) return;
    vm.setEstilista(elegido.id);
    _sincronizarCampos();
    _revalidar();
  }

  Future<void> _elegirFecha(
    BuildContext context,
    FormularioTurnoViewModel vm,
  ) async {
    final hoy = Formato.soloFecha(DateTime.now());
    final inicial = vm.fecha ?? hoy;
    final elegida = await showDatePicker(
      context: context,
      initialDate: inicial.isBefore(hoy) ? hoy : inicial,
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 365)),
      selectableDayPredicate: (dia) => dia.weekday != DateTime.sunday,
      helpText: 'Fecha del turno',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (elegida == null || !mounted) return;
    vm.setFecha(elegida);
    _sincronizarCampos();
    _revalidar();
  }

  Future<void> _guardar(
    BuildContext context,
    FormularioTurnoViewModel vm,
  ) async {
    final formularioValido = _formKey.currentState?.validate() ?? false;
    final error = vm.validar();
    if (!formularioValido || error != null) {
      _enfocarPrimerError(vm);
      mostrarSnack(context, 'Revisa los campos marcados');
      return;
    }
    final turno = vm.guardar();
    if (turno == null) {
      mostrarSnack(context, 'No se pudo guardar el turno');
      return;
    }
    _popConResultado(turno);
  }

  /// Cierra la pantalla después de permitir explícitamente la salida.
  ///
  /// Se marca [_permitirSalida] y se espera al siguiente frame para que
  /// [PopScope] reconstruya con `canPop: true` antes de hacer el pop.
  void _popConResultado(Object? resultado) {
    setState(() => _permitirSalida = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop(resultado);
      } else {
        context.go('/agenda');
      }
    });
  }

  void _enfocarPrimerError(FormularioTurnoViewModel vm) {
    if (vm.errorCliente != null) {
      _focoCliente.requestFocus();
    } else if (vm.errorEstilista != null) {
      _focoEstilista.requestFocus();
    } else if (vm.errorFecha != null) {
      _focoFecha.requestFocus();
    } else {
      _focoNotas.requestFocus();
    }
  }

  Future<void> _intentarSalir() async {
    if (_permitirSalida || !(_vm?.hayCambios ?? false)) {
      _popConResultado(null);
      return;
    }
    final salir = await confirmarAccion(
      context,
      titulo: '¿Descartar los cambios?',
      mensaje:
          'Si sales ahora se perderán los datos que escribiste en este formulario.',
      textoConfirmar: 'Descartar',
    );
    if (!mounted || !salir) return;
    _popConResultado(null);
  }

  void _confirmarSalida() {
    _intentarSalir();
  }

  Widget _turnoInexistente(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 64),
            const SizedBox(height: 16),
            Text(
              'Turno no encontrado',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'El turno que intentas editar no existe o fue eliminado.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _volver,
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }

  void _volver() {
    _popConResultado(null);
  }
}

// ---------------------------------------------------------------- auxiliares

class _Leyenda extends StatelessWidget {
  const _Leyenda({required this.color, required this.etiqueta, this.borde});

  final Color color;
  final Color? borde;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: borde ?? Colors.transparent,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          etiqueta,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SelectorClienteHoja extends StatelessWidget {
  const _SelectorClienteHoja({
    required this.viewModel,
    required this.seleccionadoId,
  });

  final ClientesViewModel viewModel;
  final String? seleccionadoId;

  @override
  Widget build(BuildContext context) {
    final clientes = viewModel.clientes;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Text(
              'Selecciona un cliente',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (clientes.isEmpty)
            const Expanded(
              child: Center(child: Text('Todavía no hay clientes registrados')),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: clientes.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final cliente = clientes[index];
                  final seleccionado = cliente.id == seleccionadoId;
                  return ListTile(
                    leading: AvatarInicial(nombre: cliente.nombre, radio: 22),
                    title: Text(cliente.nombre),
                    subtitle: Text(
                      '${cliente.telefono} · ${cliente.genero.etiqueta}',
                    ),
                    trailing: seleccionado
                        ? Icon(
                            Icons.check,
                            color: Theme.of(context).colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(cliente),
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () async {
                  final nuevo = await mostrarHojaCliente(
                    context,
                    viewModel: viewModel,
                  );
                  if (nuevo != null && context.mounted) {
                    Navigator.of(context).pop(nuevo);
                  }
                },
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Crear cliente nuevo'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectorEstilistaHoja extends StatelessWidget {
  const _SelectorEstilistaHoja({
    required this.estilistas,
    required this.seleccionadoId,
  });

  final List<Estilista> estilistas;
  final String? seleccionadoId;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Text(
              'Selecciona un estilista',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: estilistas.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final estilista = estilistas[index];
                final seleccionado = estilista.id == seleccionadoId;
                return ListTile(
                  leading: AvatarInicial(nombre: estilista.nombre, radio: 22),
                  title: Text(estilista.nombre),
                  subtitle: Text(
                    '${estilista.serviciosIds.length} servicios disponibles',
                  ),
                  trailing: seleccionado
                      ? Icon(
                          Icons.check,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(estilista),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
