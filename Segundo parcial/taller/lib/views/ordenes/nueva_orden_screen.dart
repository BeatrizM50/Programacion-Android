import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/modelos/consultas.dart';
import '../../domain/tipo_equipo.dart';
import '../../viewmodels/nueva_orden_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/iconos.dart';

enum _ModoRegistro { equipoNuevo, equipoExistente }

/// Registro de una visita al taller.
///
/// Se puede crear el equipo desde cero (dueño + datos del dispositivo) o
/// registrar una nueva visita para un equipo que ya está en el taller.
class NuevaOrdenScreen extends ConsumerStatefulWidget {
  const NuevaOrdenScreen({
    super.key,
    this.equipoIdInicial,
    this.descripcionEquipoInicial,
  });

  final int? equipoIdInicial;
  final String? descripcionEquipoInicial;

  @override
  ConsumerState<NuevaOrdenScreen> createState() => _NuevaOrdenScreenState();
}

class _NuevaOrdenScreenState extends ConsumerState<NuevaOrdenScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _telefono = TextEditingController();
  final _marca = TextEditingController();
  final _modelo = TextEditingController();
  final _numeroSerie = TextEditingController();
  final _falla = TextEditingController();
  final _busquedaEquipo = TextEditingController();

  late _ModoRegistro _modo;
  TipoEquipo _tipo = TipoEquipo.celular;
  int? _equipoSeleccionadoId;
  String? _equipoSeleccionadoTexto;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    _modo = widget.equipoIdInicial == null
        ? _ModoRegistro.equipoNuevo
        : _ModoRegistro.equipoExistente;
    _equipoSeleccionadoId = widget.equipoIdInicial;
    _equipoSeleccionadoTexto = widget.descripcionEquipoInicial;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(nuevaOrdenViewModelProvider.notifier).limpiarError();
      }
    });
  }

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    _marca.dispose();
    _modelo.dispose();
    _numeroSerie.dispose();
    _falla.dispose();
    _busquedaEquipo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_modo == _ModoRegistro.equipoExistente &&
        _equipoSeleccionadoId == null) {
      _avisar('Selecciona el equipo que vuelve al taller.');
      return;
    }

    setState(() => _guardando = true);
    final viewModel = ref.read(nuevaOrdenViewModelProvider.notifier);

    final bool guardado;
    if (_modo == _ModoRegistro.equipoNuevo) {
      guardado = await viewModel.registrarNueva(
        nombreCliente: _nombre.text,
        telefono: _telefono.text,
        tipo: _tipo,
        marca: _marca.text,
        modelo: _modelo.text,
        numeroSerie: _numeroSerie.text,
        fallaReportada: _falla.text,
      );
    } else {
      guardado = await viewModel.registrarExistente(
        equipoId: _equipoSeleccionadoId!,
        fallaReportada: _falla.text,
      );
    }

    if (!mounted) return;
    setState(() => _guardando = false);

    if (guardado) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Orden registrada correctamente.')),
      );
      Navigator.of(context).pop();
      return;
    }

    final error =
        ref.read(nuevaOrdenViewModelProvider).error ??
        'No se pudo registrar la orden.';
    _avisar(error);
  }

  void _avisar(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva orden')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            SegmentedButton<_ModoRegistro>(
              segments: const [
                ButtonSegment(
                  value: _ModoRegistro.equipoNuevo,
                  label: Text('Equipo nuevo'),
                  icon: Icon(Icons.add_circle_outline),
                ),
                ButtonSegment(
                  value: _ModoRegistro.equipoExistente,
                  label: Text('Equipo existente'),
                  icon: Icon(Icons.history),
                ),
              ],
              selected: {_modo},
              showSelectedIcon: false,
              onSelectionChanged: (seleccion) {
                setState(() {
                  _modo = seleccion.first;
                  if (_modo == _ModoRegistro.equipoNuevo) {
                    _equipoSeleccionadoId = null;
                    _equipoSeleccionadoTexto = null;
                  }
                });
              },
            ),
            const SizedBox(height: 16),
            if (_modo == _ModoRegistro.equipoNuevo)
              ..._camposEquipoNuevo()
            else
              ..._camposEquipoExistente(),
            const SizedBox(height: 16),
            Tarjeta(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SeccionTitulo(
                    titulo: 'Falla reportada',
                    icono: Icons.report_problem_outlined,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _falla,
                    maxLines: 3,
                    minLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      hintText: '¿Qué problema trae el equipo?',
                    ),
                    validator: (valor) {
                      if (valor == null || valor.trim().isEmpty) {
                        return 'Describe la falla que reporta el cliente.';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _guardando ? null : _guardar,
              icon: _guardando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(_guardando ? 'Guardando…' : 'Registrar orden'),
            ),
            const SizedBox(height: 10),
            Text(
              'La orden se crea en estado "Recibida". Luego cualquier técnico '
              'puede tomarla desde el detalle.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: esquema.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _camposEquipoNuevo() {
    return [
      Tarjeta(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SeccionTitulo(
              titulo: 'Datos del dueño',
              icono: Icons.person_outline,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nombre,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre y apellidos',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (valor) =>
                  (valor == null || valor.trim().isEmpty)
                  ? 'Escribe el nombre del dueño.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _telefono,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Teléfono',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (valor) =>
                  (valor == null || valor.trim().isEmpty)
                  ? 'Escribe un teléfono de contacto.'
                  : null,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Tarjeta(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SeccionTitulo(
              titulo: 'Datos del equipo',
              icono: Icons.devices_other,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TipoEquipo>(
              initialValue: _tipo,
              decoration: const InputDecoration(labelText: 'Tipo de equipo'),
              items: [
                for (final tipo in TipoEquipo.values)
                  DropdownMenuItem(value: tipo, child: Text(tipo.etiqueta)),
              ],
              onChanged: (valor) =>
                  setState(() => _tipo = valor ?? TipoEquipo.celular),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _marca,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Marca'),
                    validator: (valor) =>
                        (valor == null || valor.trim().isEmpty)
                        ? 'Requerido'
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _modelo,
                    decoration: const InputDecoration(labelText: 'Modelo'),
                    validator: (valor) =>
                        (valor == null || valor.trim().isEmpty)
                        ? 'Requerido'
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _numeroSerie,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Número de serie',
                prefixIcon: Icon(Icons.qr_code_2),
              ),
              validator: (valor) =>
                  (valor == null || valor.trim().isEmpty)
                  ? 'El número de serie identifica al equipo.'
                  : null,
            ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _camposEquipoExistente() {
    final esquema = Theme.of(context).colorScheme;
    final seleccionado = _equipoSeleccionadoId != null;

    if (seleccionado) {
      return [
        Tarjeta(
          color: esquema.primaryContainer.withValues(alpha: 0.35),
          child: Row(
            children: [
              Icon(Icons.verified_outlined, color: esquema.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Equipo seleccionado',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: esquema.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _equipoSeleccionadoTexto ?? 'Equipo #$_equipoSeleccionadoId',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _equipoSeleccionadoId = null;
                  _equipoSeleccionadoTexto = null;
                }),
                child: const Text('Cambiar'),
              ),
            ],
          ),
        ),
      ];
    }

    final equiposAsync = ref.watch(
      equiposParaSeleccionProvider(_busquedaEquipo.text),
    );

    return [
      Tarjeta(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SeccionTitulo(
              titulo: 'Buscar equipo',
              subtitulo: 'Por marca, modelo, serie o dueño',
              icono: Icons.search,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _busquedaEquipo,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Ej. Samsung, SM-A525, María…',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            equiposAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              ),
              error: (error, _) => Text('No se pudo buscar: $error'),
              data: (equipos) {
                if (equipos.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No se encontraron equipos. Si es la primera visita, '
                      'regístralo como "Equipo nuevo".',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }
                final visibles = equipos.take(8).toList(growable: false);
                return Column(
                  children: [
                    for (final equipo in visibles)
                      _OpcionEquipo(
                        equipo: equipo,
                        alSeleccionar: () => setState(() {
                          _equipoSeleccionadoId = equipo.equipo.id;
                          _equipoSeleccionadoTexto =
                              '${equipo.descripcion} · ${equipo.cliente.nombre}';
                        }),
                      ),
                    if (equipos.length > visibles.length)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Hay más resultados. Escribe para filtrar.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ];
  }
}

class _OpcionEquipo extends StatelessWidget {
  const _OpcionEquipo({required this.equipo, required this.alSeleccionar});

  final EquipoConCliente equipo;
  final VoidCallback alSeleccionar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: alSeleccionar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          children: [
            IconoEquipo(
              tipo: TipoEquipo.desdeNombre(equipo.equipo.tipo),
              tamano: 38,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    equipo.descripcion,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${equipo.cliente.nombre} · Serie ${equipo.equipo.numeroSerie}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: esquema.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${equipo.cantidadOrdenes} visitas',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: esquema.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right, color: esquema.onSurfaceVariant, size: 20),
          ],
        ),
      ),
    );
  }
}

/// Abre el formulario de una nueva orden.
Future<void> abrirNuevaOrden(
  BuildContext context, {
  int? equipoIdInicial,
  String? descripcionEquipoInicial,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => NuevaOrdenScreen(
        equipoIdInicial: equipoIdInicial,
        descripcionEquipoInicial: descripcionEquipoInicial,
      ),
    ),
  );
}
