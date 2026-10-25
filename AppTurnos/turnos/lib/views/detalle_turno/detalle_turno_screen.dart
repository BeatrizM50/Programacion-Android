import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/app_store.dart';
import '../../data/turco_scope.dart';
import '../../models/enums.dart';
import '../../theme/app_theme.dart';
import '../../utils/formato.dart';
import '../../viewmodels/detalle_turno_viewmodel.dart';
import '../../widgets/avatar_inicial.dart';
import '../../widgets/dialogos.dart';
import '../../widgets/estado_badge.dart';
import '../../widgets/mensaje_vacio.dart';

/// RF2 · Detalle de un turno con sus acciones.
class DetalleTurnoScreen extends StatefulWidget {
  const DetalleTurnoScreen({super.key, required this.turnoId});

  final String turnoId;

  @override
  State<DetalleTurnoScreen> createState() => _DetalleTurnoScreenState();
}

class _DetalleTurnoScreenState extends State<DetalleTurnoScreen> {
  AppStore? _store;
  DetalleTurnoViewModel? _vm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = TurcoScope.of(context);
    if (!identical(store, _store)) {
      _vm?.dispose();
      _store = store;
      _vm = DetalleTurnoViewModel(store, widget.turnoId);
    }
  }

  @override
  void dispose() {
    _vm?.dispose();
    super.dispose();
  }

  void _volver() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/agenda');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = _vm!;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        if (vm.noExiste) return _noEncontrado(context);
        final turno = vm.turno!;
        final cliente = vm.cliente;
        final estilista = vm.estilista;
        final scheme = Theme.of(context).colorScheme;
        final colores = context.turco;
        final texto = Theme.of(context).textTheme;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: _volver,
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Volver',
            ),
            title: const Text('Detalle del turno'),
          ),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                // ------------------------------------------------ cliente
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AvatarInicial(
                            nombre: cliente?.nombre ?? '?',
                            fondo: cliente?.genero == Genero.hombre
                                ? colores.avatarHombre
                                : colores.avatarMujer,
                            radio: 34,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cliente?.nombre ?? 'Cliente eliminado',
                                  style: texto.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.phone_outlined,
                                      size: 18,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      cliente?.telefono ?? '—',
                                      style: texto.bodyLarge?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          EstadoBadge(estado: turno.estado),
                        ],
                      ),
                      const SizedBox(height: 18),
                      DatoConIcono(
                        icono: Icons.calendar_today_outlined,
                        etiqueta: 'Fecha',
                        valor: Formato.fechaLarga(turno.inicio),
                      ),
                      const SizedBox(height: 14),
                      DatoConIcono(
                        icono: Icons.schedule,
                        etiqueta: 'Hora',
                        valor:
                            '${Formato.rangoHora(turno.inicio, vm.fin!)} (${Formato.duracion(vm.duracion)})',
                      ),
                      const SizedBox(height: 14),
                      DatoConIcono(
                        icono: Icons.person_outline,
                        etiqueta: 'Estilista',
                        valor: estilista?.nombre ?? '—',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // ----------------------------------------------- servicios
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Servicios',
                        style: texto.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < vm.servicios.length; i++) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    vm.servicios[i].nombre,
                                    style: texto.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    Formato.duracion(
                                      vm.servicios[i].duracionMinutos,
                                    ),
                                    style: texto.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              Formato.moneda(vm.servicios[i].precio),
                              style: texto.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        if (i != vm.servicios.length - 1) ...[
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 12),
                        ],
                      ],
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Total',
                              style: texto.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            Formato.moneda(vm.precio),
                            style: texto.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colores.ingreso,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // -------------------------------------------------- notas
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notas',
                        style: texto.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if ((turno.notas ?? '').isEmpty)
                        Text(
                          'Sin notas',
                          style: texto.bodyLarge?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        )
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 220),
                          child: Scrollbar(
                            child: SingleChildScrollView(
                              child: Text(
                                turno.notas!,
                                style: texto.bodyLarge?.copyWith(height: 1.4),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Creado el ${Formato.fecha(turno.creadoEn)} · Modificado el ${Formato.fecha(turno.modificadoEn)}',
                  style: texto.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (!vm.esEditable) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Turno ${turno.estado.etiqueta.toLowerCase()}: solo lectura',
                        style: texto.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          bottomNavigationBar: vm.esEditable
              ? SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _editar(context, vm),
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          label: const Text('Editar'),
                        ),
                        FilledButton.icon(
                          onPressed: () => _completar(context, vm),
                          style: FilledButton.styleFrom(
                            backgroundColor: scheme.secondaryContainer,
                            foregroundColor: scheme.onSecondaryContainer,
                          ),
                          icon: const Icon(Icons.check, size: 20),
                          label: const Text('Completar'),
                        ),
                        TextButton.icon(
                          onPressed: () => _cancelar(context, vm),
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.error,
                          ),
                          icon: const Icon(Icons.block, size: 20),
                          label: const Text('Cancelar'),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }

  Widget _noEncontrado(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _volver,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Detalle del turno'),
      ),
      body: Column(
        children: [
          const Expanded(
            child: MensajeVacio(
              icono: Icons.search_off,
              titulo: 'Turno no encontrado',
              descripcion:
                  'No existe un turno con el identificador solicitado. Puede que se haya eliminado o que el enlace sea incorrecto.',
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _volver,
                child: const Text('Volver a la agenda'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editar(
    BuildContext context,
    DetalleTurnoViewModel vm,
  ) async {
    final actualizado = await context.push<bool>(
      '/turno/${vm.turnoId}/editar',
    );
    if (!context.mounted || actualizado != true) return;
    mostrarSnack(context, 'Turno actualizado');
  }

  Future<void> _completar(
    BuildContext context,
    DetalleTurnoViewModel vm,
  ) async {
    final turno = vm.turno!;
    final confirmado = await confirmarAccion(
      context,
      titulo: '¿Marcar como completado?',
      mensaje:
          'El turno de ${vm.cliente?.nombre ?? 'el cliente'} (${Formato.rangoHora(turno.inicio, vm.fin!)}) pasará al historial como completado.',
      textoConfirmar: 'Completar',
      destructivo: false,
      icono: Icons.check_circle_outline,
    );
    if (!context.mounted || !confirmado) return;
    vm.completar();
    mostrarSnack(context, 'Turno completado');
  }

  Future<void> _cancelar(
    BuildContext context,
    DetalleTurnoViewModel vm,
  ) async {
    final turno = vm.turno!;
    final confirmado = await confirmarAccion(
      context,
      titulo: '¿Cancelar este turno?',
      mensaje:
          'El horario de ${vm.cliente?.nombre ?? 'el cliente'} (${Formato.rangoHora(turno.inicio, vm.fin!)}) quedará libre. Esta acción no se puede deshacer.',
      textoConfirmar: 'Cancelar turno',
    );
    if (!context.mounted || !confirmado) return;
    vm.cancelar();
    mostrarSnack(context, 'Turno cancelado');
  }
}
