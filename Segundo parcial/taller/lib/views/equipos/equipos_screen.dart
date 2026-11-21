import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/tipo_equipo.dart';
import '../../viewmodels/equipos_viewmodel.dart';
import '../widgets/comunes.dart';
import '../widgets/iconos.dart';
import 'equipo_detalle_screen.dart';

/// Listado de equipos registrados en el taller.
class EquiposScreen extends ConsumerStatefulWidget {
  const EquiposScreen({super.key});

  @override
  ConsumerState<EquiposScreen> createState() => _EquiposScreenState();
}

class _EquiposScreenState extends ConsumerState<EquiposScreen> {
  late final TextEditingController _busqueda;

  @override
  void initState() {
    super.initState();
    _busqueda = TextEditingController(
      text: ref.read(busquedaEquiposProvider),
    );
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final equiposAsync = ref.watch(equiposProvider);
    final esquema = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Equipos')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _busqueda,
              onChanged: (valor) =>
                  ref.read(busquedaEquiposProvider.notifier).actualizar(valor),
              decoration: InputDecoration(
                hintText: 'Buscar por equipo, serie o dueño',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busqueda.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar',
                        onPressed: () {
                          _busqueda.clear();
                          ref
                              .read(busquedaEquiposProvider.notifier)
                              .limpiar();
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
          ),
          Expanded(
            child: equiposAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => MensajeError(
                mensaje: '$error',
                alReintentar: () => ref.invalidate(equiposProvider),
              ),
              data: (equipos) {
                if (equipos.isEmpty) {
                  return MensajeVacio(
                    icono: Icons.devices_other_outlined,
                    titulo: _busqueda.text.trim().isEmpty
                        ? 'Sin equipos registrados'
                        : 'Sin resultados',
                    mensaje: _busqueda.text.trim().isEmpty
                        ? 'Los equipos se crean al registrar la primera orden.'
                        : 'Prueba con otro nombre, marca, modelo o serie.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: equipos.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, indice) {
                    final item = equipos[indice];
                    return Tarjeta(
                      padding: const EdgeInsets.all(14),
                      onTap: () =>
                          abrirEquipoDetalle(context, item.equipo.id),
                      child: Row(
                        children: [
                          IconoEquipo(
                            tipo: TipoEquipo.desdeNombre(item.equipo.tipo),
                            tamano: 44,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.descripcion,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Serie ${item.equipo.numeroSerie}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: esquema.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.cliente.nombre} · ${item.cliente.telefono}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: esquema.primaryContainer.withValues(
                                alpha: 0.5,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${item.cantidadOrdenes}',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: esquema.onPrimaryContainer,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
