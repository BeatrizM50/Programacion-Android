import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/turco_scope.dart';
import '../../models/datos_iniciales.dart';
import '../../models/enums.dart';
import '../../models/servicio.dart';
import '../../models/turno.dart';
import '../../theme/app_theme.dart';
import '../../utils/formato.dart';
import '../../viewmodels/servicios_viewmodel.dart';
import '../../widgets/dialogos.dart';
import '../../widgets/mensaje_vacio.dart';

/// RF5 · Catálogo de servicios en cuadrícula.
class ServiciosScreen extends StatefulWidget {
  const ServiciosScreen({super.key});

  @override
  State<ServiciosScreen> createState() => _ServiciosScreenState();
}

class _ServiciosScreenState extends State<ServiciosScreen> {
  ServiciosViewModel? _vm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vm ??= ServiciosViewModel(TurcoScope.of(context));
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
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Text(
                    'Servicios',
                    style: texto.titleLarge?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                  child: Text(
                    'Toca un servicio para reservar',
                    style: texto.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Todas'),
                        selected: vm.categoria == null,
                        onSelected: (_) => vm.filtrarCategoria(null),
                      ),
                      for (final categoria in CategoriaServicio.values) ...[
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(categoria.etiqueta),
                          selected: vm.categoria == categoria,
                          onSelected: (_) => vm.filtrarCategoria(categoria),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<Publico?>(
                      segments: const [
                        ButtonSegment(value: null, label: Text('Todos')),
                        ButtonSegment(
                          value: Publico.mujeres,
                          label: Text('Mujeres'),
                        ),
                        ButtonSegment(
                          value: Publico.hombres,
                          label: Text('Hombres'),
                        ),
                      ],
                      selected: {vm.publico},
                      onSelectionChanged: (seleccion) =>
                          vm.filtrarPublico(seleccion.first),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final servicios = vm.servicios;
                      if (!vm.hayResultados) {
                        return const MensajeVacio(
                          icono: Icons.filter_alt_off_outlined,
                          titulo: 'Sin resultados',
                          descripcion:
                              'Ningún servicio coincide con los filtros seleccionados.',
                        );
                      }
                      final columnas = ServiciosViewModel.columnasPara(
                        constraints.maxWidth,
                      );
                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: servicios.length,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columnas,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              mainAxisExtent: 232,
                            ),
                        itemBuilder: (context, index) {
                          final servicio = servicios[index];
                          return _TarjetaServicio(
                            servicio: servicio,
                            onTap: () => _reservar(context, servicio.id),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _reservar(BuildContext context, String servicioId) async {
    final turno = await context.push<Turno>(
      '/turno/nuevo',
      extra: DatosInicialesTurno(servicioId: servicioId),
    );
    if (!context.mounted || turno == null) return;
    mostrarSnack(
      context,
      'Turno guardado para el ${Formato.fechaLarga(turno.inicio).toLowerCase()}',
      accion: 'Ver',
      alPulsar: () => context.push('/turno/${turno.id}'),
    );
  }
}

class _TarjetaServicio extends StatelessWidget {
  const _TarjetaServicio({required this.servicio, required this.onTap});

  final Servicio servicio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colores = context.turco;
    final texto = Theme.of(context).textTheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 92,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colores.servicioFondo,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  servicio.categoria.icono,
                  size: 46,
                  color: colores.servicioIcono,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                servicio.nombre,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: texto.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${servicio.duracionMinutos} min',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: texto.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    Formato.moneda(servicio.precio),
                    style: texto.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colores.ingreso,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  servicio.publico.etiqueta,
                  style: texto.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
