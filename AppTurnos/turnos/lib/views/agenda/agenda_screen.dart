import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/app_store.dart';
import '../../data/turco_scope.dart';
import '../../models/datos_iniciales.dart';
import '../../models/enums.dart';
import '../../models/turno.dart';
import '../../utils/formato.dart';
import '../../viewmodels/agenda_viewmodel.dart';
import '../../viewmodels/tema_viewmodel.dart';
import '../../widgets/barra_superior.dart';
import '../../widgets/dialogos.dart';
import '../../widgets/mensaje_vacio.dart';
import '../../widgets/resumen_dia.dart';
import '../../widgets/selector_tema.dart';
import '../../widgets/turno_card.dart';

/// RF1 · Pantalla inicial con los turnos de un día.
class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key, this.estilistaId});

  /// Parámetro de consulta `/agenda?estilista=...`.
  final String? estilistaId;

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  AppStore? _store;
  AgendaViewModel? _vm;
  TemaViewModel? _tema;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = TurcoScope.of(context);
    if (!identical(store, _store)) {
      _vm?.dispose();
      _tema?.dispose();
      _store = store;
      _vm = AgendaViewModel(store)
        ..establecerEstilista(widget.estilistaId);
      _tema = TemaViewModel(store);
    }
  }

  @override
  void didUpdateWidget(covariant AgendaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.estilistaId != widget.estilistaId) {
      _vm?.establecerEstilista(widget.estilistaId);
    }
  }

  @override
  void dispose() {
    _vm?.dispose();
    _tema?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = _vm!;
    final tema = _tema!;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: Listenable.merge([vm, tema]),
          builder: (context, _) {
            final turnos = vm.turnos;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: BarraSuperiorTurco(
                    onTema: () => mostrarSelectorTema(context, tema),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 110),
                    itemCount: 1 + (turnos.isEmpty ? 1 : turnos.length),
                    itemBuilder: (context, index) {
                      if (index == 0) return _cabecera(context, vm);
                      if (turnos.isEmpty) return _vacio(context, vm);
                      final turno = turnos[index - 1];
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                        child: _tarjeta(context, turno),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _nuevoTurno(context, vm),
        icon: const Icon(Icons.add),
        label: const Text(
          'Nuevo turno',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
    );
  }

  Widget _cabecera(BuildContext context, AgendaViewModel vm) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => vm.irASemana(-1),
                tooltip: 'Semana anterior',
                icon: const Icon(Icons.chevron_left),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    vm.tituloMes,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => vm.irASemana(1),
                tooltip: 'Semana siguiente',
                icon: const Icon(Icons.chevron_right),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _elegirFecha(context, vm),
                icon: const Icon(Icons.calendar_today_outlined, size: 20),
                label: const Text('Elegir fecha'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          _tiraDias(context, vm),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              'Domingo: salón cerrado',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ResumenDia(
              programados: vm.programados,
              completados: vm.completados,
              ingreso: vm.ingreso,
            ),
          ),
          const SizedBox(height: 14),
          _filtroEstilistas(context, vm),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 8),
            child: _filtroEstados(context, vm),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _tiraDias(BuildContext context, AgendaViewModel vm) {
    return SizedBox(
      height: 80,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final ancho = (constraints.maxWidth - 16) / 7;
          final dias = vm.semana;
          return Padding(
            padding: const EdgeInsets.only(left: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dias.length,
              itemBuilder: (context, index) {
                final dia = dias[index];
                return SizedBox(
                  width: ancho,
                  child: _dia(context, vm, dia),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _dia(BuildContext context, AgendaViewModel vm, DateTime dia) {
    final scheme = Theme.of(context).colorScheme;
    final seleccionado = Formato.mismoDia(dia, vm.fechaSeleccionada);
    final domingo = dia.weekday == DateTime.sunday;
    final colorTexto = domingo
        ? scheme.onSurfaceVariant.withValues(alpha: 0.45)
        : scheme.onSurface;
    return InkWell(
      onTap: () => vm.seleccionarFecha(dia),
      borderRadius: BorderRadius.circular(22),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: seleccionado ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                Formato.diaSemanaCorto(dia),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: seleccionado
                      ? scheme.onPrimary.withValues(alpha: 0.9)
                      : colorTexto,
                  fontWeight: seleccionado
                      ? FontWeight.w600
                      : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${dia.day}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: seleccionado ? scheme.onPrimary : colorTexto,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filtroEstilistas(BuildContext context, AgendaViewModel vm) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 8, right: 8),
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('Todos'),
            selected: vm.estilistaId == null,
            onSelected: (_) => vm.establecerEstilista(null),
          ),
          for (final estilista in vm.estilistas) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(
                estilista.nombre.split(' ').first,
              ),
              selected: vm.estilistaId == estilista.id,
              onSelected: (_) => vm.filtrarPorEstilista(estilista.id),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filtroEstados(BuildContext context, AgendaViewModel vm) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<EstadoTurno?>(
        segments: const [
          ButtonSegment(value: null, label: Text('Todos')),
          ButtonSegment(
            value: EstadoTurno.programado,
            label: Text('Program.'),
          ),
          ButtonSegment(
            value: EstadoTurno.completado,
            label: Text('Complet.'),
          ),
          ButtonSegment(value: EstadoTurno.cancelado, label: Text('Cancel.')),
        ],
        selected: {vm.estado},
        onSelectionChanged: (seleccion) =>
            vm.filtrarPorEstado(seleccion.first),
      ),
    );
  }

  Widget _tarjeta(BuildContext context, Turno turno) {
    final store = _store!;
    final cliente = store.clientePorId(turno.clienteId);
    final estilista = store.estilistaPorId(turno.estilistaId);
    final servicios = store.serviciosDe(turno.serviciosIds);
    return TurnoCard(
      cliente: cliente?.nombre ?? 'Cliente eliminado',
      servicios: servicios.map((s) => s.nombre).join(' + '),
      estilista: estilista?.nombre ?? 'Sin estilista',
      estado: turno.estado,
      inicio: turno.inicio,
      fin: store.finTurno(turno),
      onTap: () => context.push('/turno/${turno.id}'),
      onLongPress: turno.estado.esProgramado
          ? () => _accionesRapidas(context, turno)
          : null,
    );
  }

  Widget _vacio(BuildContext context, AgendaViewModel vm) {
    final domingo = vm.esDomingo;
    final filtros = vm.filtrosSinResultados;
    final titulo = domingo
        ? 'El salón está cerrado'
        : filtros
        ? 'Sin resultados'
        : 'No hay turnos para este día';
    final descripcion = domingo
        ? 'Los domingos no se atiende. Elige otro día en la tira superior.'
        : filtros
        ? 'Ningún turno coincide con los filtros seleccionados.'
        : 'Crea el primer turno con el botón de abajo o cambia los filtros.';
    final icono = domingo
        ? Icons.event_busy
        : filtros
        ? Icons.filter_alt_off_outlined
        : Icons.calendar_month_outlined;
    return SizedBox(
      height: 380,
      child: MensajeVacio(
        icono: icono,
        titulo: titulo,
        descripcion: descripcion,
      ),
    );
  }

  Future<void> _elegirFecha(BuildContext context, AgendaViewModel vm) async {
    final hoy = Formato.soloFecha(DateTime.now());
    final elegida = await showDatePicker(
      context: context,
      initialDate: vm.fechaSeleccionada,
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 365)),
      helpText: 'Elegir fecha',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (elegida != null) vm.seleccionarFecha(elegida);
  }

  Future<void> _nuevoTurno(BuildContext context, AgendaViewModel vm) async {
    final resultado = await context.push<Turno>(
      '/turno/nuevo',
      extra: DatosInicialesTurno(fecha: vm.fechaSeleccionada),
    );
    if (!context.mounted || resultado == null) return;
    vm.seleccionarFecha(resultado.inicio);
    mostrarSnack(
      context,
      'Turno guardado para el ${Formato.fechaLarga(resultado.inicio).toLowerCase()}',
      accion: 'Ver',
      alPulsar: () => context.push('/turno/${resultado.id}'),
    );
  }

  Future<void> _accionesRapidas(BuildContext context, Turno turno) async {
    final store = _store!;
    final cliente = store.clientePorId(turno.clienteId);
    final estilista = store.estilistaPorId(turno.estilistaId);
    final servicios = store.serviciosDe(turno.serviciosIds);
    final accion = await mostrarHoja<String>(
      context,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${cliente?.nombre ?? 'Turno'} · ${Formato.hora(turno.inicio)}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${servicios.map((s) => s.nombre).join(' + ')} · ${estilista?.nombre ?? ''}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.check_circle_outline,
                color: Theme.of(context).colorScheme.primary,
                size: 28,
              ),
              title: const Text('Marcar como completado'),
              onTap: () => Navigator.of(context).pop('completar'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.block,
                color: Theme.of(context).colorScheme.error,
                size: 28,
              ),
              title: Text(
                'Cancelar turno',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () => Navigator.of(context).pop('cancelar'),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted || accion == null) return;
    if (accion == 'completar') {
      final confirmado = await confirmarAccion(
        context,
        titulo: '¿Marcar como completado?',
        mensaje:
            'El turno de ${cliente?.nombre ?? 'el cliente'} (${Formato.rangoHora(turno.inicio, store.finTurno(turno))}) pasará al historial como completado.',
        textoConfirmar: 'Completar',
        destructivo: false,
        icono: Icons.check_circle_outline,
      );
      if (!context.mounted || !confirmado) return;
      store.completarTurno(turno.id);
      mostrarSnack(context, 'Turno completado');
    } else {
      final confirmado = await confirmarAccion(
        context,
        titulo: '¿Cancelar este turno?',
        mensaje:
            'El horario de ${cliente?.nombre ?? 'el cliente'} (${Formato.rangoHora(turno.inicio, store.finTurno(turno))}) quedará libre. Esta acción no se puede deshacer.',
        textoConfirmar: 'Cancelar turno',
      );
      if (!context.mounted || !confirmado) return;
      store.cancelarTurno(turno.id);
      mostrarSnack(context, 'Turno cancelado');
    }
  }
}
