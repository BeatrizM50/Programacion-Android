import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/app_store.dart';
import '../../data/turco_scope.dart';
import '../../models/cliente.dart';
import '../../models/datos_iniciales.dart';
import '../../models/enums.dart';
import '../../models/turno.dart';
import '../../theme/app_theme.dart';
import '../../utils/formato.dart';
import '../../viewmodels/clientes_viewmodel.dart';
import '../../widgets/avatar_inicial.dart';
import '../../widgets/dialogos.dart';
import '../../widgets/estado_badge.dart';
import '../../widgets/mensaje_vacio.dart';
import 'formulario_cliente.dart';

/// RF4 · Lista de clientes con búsqueda, filtro e historial.
class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  AppStore? _store;
  ClientesViewModel? _vm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = TurcoScope.of(context);
    if (!identical(store, _store)) {
      _vm?.dispose();
      _store = store;
      _vm = ClientesViewModel(store);
    }
  }

  @override
  void dispose() {
    _vm?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = _vm!;
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) {
            final clientes = vm.clientes;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Clientes',
                          style: texto.titleLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _nuevoCliente(context, vm),
                        icon: const Icon(Icons.person_add_alt_1, size: 22),
                        color: scheme.onSurfaceVariant,
                        tooltip: 'Nuevo cliente',
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                  child: TextField(
                    onChanged: vm.buscar,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Buscar por nombre o teléfono',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: scheme.surfaceContainerHigh,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide(color: scheme.primary),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<Genero?>(
                      segments: const [
                        ButtonSegment(value: null, label: Text('Todos')),
                        ButtonSegment(
                          value: Genero.mujer,
                          label: Text('Mujeres'),
                        ),
                        ButtonSegment(
                          value: Genero.hombre,
                          label: Text('Hombres'),
                        ),
                      ],
                      selected: {vm.genero},
                      onSelectionChanged: (seleccion) =>
                          vm.filtrarPorGenero(seleccion.first),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                  child: Text(
                    '${vm.total} ${vm.total == 1 ? 'cliente' : 'clientes'} · ${vm.totalMujeres} mujeres · ${vm.totalHombres} hombres',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: clientes.isEmpty
                      ? MensajeVacio(
                          icono: Icons.people_outline,
                          titulo: vm.hayClientes
                              ? 'Sin resultados'
                              : 'Todavía no hay clientes',
                          descripcion: vm.hayClientes
                              ? 'Ningún cliente coincide con la búsqueda o el filtro seleccionado.'
                              : 'Registra el primer cliente con el botón de abajo.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 110),
                          itemCount: clientes.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            indent: 78,
                          ),
                          itemBuilder: (context, index) {
                            final cliente = clientes[index];
                            final turnos = vm.turnosDe(cliente);
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 6,
                              ),
                              leading: AvatarInicial(
                                nombre: cliente.nombre,
                                fondo: cliente.genero == Genero.hombre
                                    ? context.turco.avatarHombre
                                    : context.turco.avatarMujer,
                                texto: context.turco.avatarTexto,
                                radio: 26,
                              ),
                              title: Text(
                                cliente.nombre,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  '${cliente.telefono} · ${cliente.genero.etiqueta}',
                                  style: TextStyle(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              trailing: Text(
                                turnos == 1 ? '1 turno' : '$turnos turnos',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                              onTap: () => _abrirCliente(context, vm, cliente),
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
        onPressed: () => _nuevoCliente(context, vm),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text(
          'Nuevo cliente',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
    );
  }

  Future<void> _nuevoCliente(
    BuildContext context,
    ClientesViewModel vm,
  ) async {
    final nuevo = await mostrarHojaCliente(context, viewModel: vm);
    if (!context.mounted || nuevo == null) return;
    mostrarSnack(context, 'Cliente ${nuevo.nombre} registrado');
  }

  Future<void> _abrirCliente(
    BuildContext context,
    ClientesViewModel vm,
    Cliente cliente,
  ) async {
    final accion = await mostrarHoja<String>(
      context,
      child: _HojaCliente(
        viewModel: vm,
        cliente: cliente,
        store: _store!,
      ),
    );
    if (!context.mounted || accion == null) return;

    switch (accion) {
      case 'nuevo':
        final turno = await context.push<Turno>(
          '/turno/nuevo',
          extra: DatosInicialesTurno(clienteId: cliente.id),
        );
        if (!context.mounted || turno == null) return;
        mostrarSnack(
          context,
          'Turno guardado para el ${Formato.fechaLarga(turno.inicio).toLowerCase()}',
          accion: 'Ver',
          alPulsar: () => context.push('/turno/${turno.id}'),
        );
      case 'editar':
        final actualizado = await mostrarHojaCliente(
          context,
          viewModel: vm,
          cliente: cliente,
        );
        if (!context.mounted || actualizado == null) return;
        mostrarSnack(context, 'Cliente actualizado');
      case 'eliminar':
        await _eliminar(context, vm, cliente);
    }
  }

  Future<void> _eliminar(
    BuildContext context,
    ClientesViewModel vm,
    Cliente cliente,
  ) async {
    final programados = vm.turnosProgramadosDe(cliente);
    if (programados > 0) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: Icon(
            Icons.info_outline,
            color: Theme.of(ctx).colorScheme.primary,
            size: 34,
          ),
          title: const Text('No se puede eliminar'),
          content: Text(
            '${cliente.nombre} tiene ${programados == 1 ? '1 turno programado' : '$programados turnos programados'}. '
            'Complétalos o cancélalos antes de eliminar el cliente.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
      return;
    }
    final confirmado = await confirmarAccion(
      context,
      titulo: '¿Eliminar a ${cliente.nombre}?',
      mensaje:
          'Se eliminará el cliente junto con su historial de turnos completados y cancelados. Esta acción no se puede deshacer.',
      textoConfirmar: 'Eliminar',
      icono: Icons.delete_outline,
    );
    if (!context.mounted || !confirmado) return;
    vm.eliminar(cliente.id);
    mostrarSnack(context, 'Cliente eliminado');
  }
}

class _HojaCliente extends StatelessWidget {
  const _HojaCliente({
    required this.viewModel,
    required this.cliente,
    required this.store,
  });

  final ClientesViewModel viewModel;
  final Cliente cliente;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final historial = store.turnosDeCliente(cliente.id);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.82,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AvatarInicial(
                  nombre: cliente.nombre,
                  fondo: cliente.genero == Genero.hombre
                      ? context.turco.avatarHombre
                      : context.turco.avatarMujer,
                  texto: context.turco.avatarTexto,
                  radio: 34,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cliente.nombre,
                        style: texto.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 17,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            cliente.telefono,
                            style: texto.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      if ((cliente.correo ?? '').isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.mail_outline,
                              size: 17,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                cliente.correo!,
                                overflow: TextOverflow.ellipsis,
                                style: texto.bodyLarge?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Historial de turnos · ${historial.length}',
              style: texto.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: historial.isEmpty
                ? Center(
                    child: Text(
                      'Este cliente todavía no tiene turnos.',
                      style: texto.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: historial.length,
                    separatorBuilder: (_, _) => const Divider(height: 18),
                    itemBuilder: (context, index) {
                      final turno = historial[index];
                      final servicios = store
                          .serviciosDe(turno.serviciosIds)
                          .map((s) => s.nombre)
                          .join(' + ');
                      return Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${Formato.fechaCorta(turno.inicio)} · $servicios',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: texto.bodyLarge,
                            ),
                          ),
                          const SizedBox(width: 8),
                          EstadoBadge(estado: turno.estado, compacto: true),
                        ],
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop('nuevo'),
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text('Nuevo turno'),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop('editar'),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Editar'),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: () => Navigator.of(context).pop('eliminar'),
                  tooltip: 'Eliminar cliente',
                  icon: Icon(Icons.delete_outline, color: scheme.error),
                  style: IconButton.styleFrom(
                    side: BorderSide(color: scheme.outline),
                    padding: const EdgeInsets.all(13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
