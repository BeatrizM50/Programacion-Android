import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../viewmodels/acciones_taller_viewmodel.dart';
import '../../viewmodels/reportes_viewmodel.dart';
import '../widgets/comunes.dart';

/// Técnicos del taller. Los inactivos no aparecen al tomar una orden.
class TecnicosScreen extends ConsumerWidget {
  const TecnicosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tecnicosAsync = ref.watch(tecnicosProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Técnicos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _crear(context, ref),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Técnico'),
      ),
      body: tecnicosAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => MensajeError(
          mensaje: '$error',
          alReintentar: () => ref.invalidate(tecnicosProvider),
        ),
        data: (tecnicos) {
          if (tecnicos.isEmpty) {
            return MensajeVacio(
              icono: Icons.groups_outlined,
              titulo: 'Sin técnicos',
              mensaje: 'Agrega a los técnicos que trabajan en el taller.',
              accion: FilledButton.icon(
                onPressed: () => _crear(context, ref),
                icon: const Icon(Icons.add),
                label: const Text('Agregar técnico'),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Un técnico inactivo conserva su historial, pero no aparece '
                  'al momento de tomar una orden.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              for (final tecnico in tecnicos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _TarjetaTecnico(tecnico: tecnico),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _crear(BuildContext context, WidgetRef ref) async {
    final nombre = await _pedirNombre(context);
    if (nombre == null || nombre.trim().isEmpty || !context.mounted) return;

    final error = await ref
        .read(accionesTallerProvider.notifier)
        .crearTecnico(nombre);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(error ?? 'Técnico agregado.'),
          backgroundColor: error == null
              ? null
              : Theme.of(context).colorScheme.error,
        ),
      );
  }

  Future<String?> _pedirNombre(BuildContext context) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo técnico'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nombre y apellidos',
          ),
          onSubmitted: (valor) => Navigator.of(context).pop(valor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }
}

class _TarjetaTecnico extends ConsumerWidget {
  const _TarjetaTecnico({required this.tecnico});

  final Tecnico tecnico;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final esquema = Theme.of(context).colorScheme;

    return Tarjeta(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: tecnico.activo
                ? esquema.primaryContainer
                : esquema.surfaceContainerHighest,
            child: Text(
              tecnico.nombre.isEmpty
                  ? '?'
                  : tecnico.nombre.trim().substring(0, 1).toUpperCase(),
              style: TextStyle(
                color: tecnico.activo
                    ? esquema.onPrimaryContainer
                    : esquema.onSurfaceVariant,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tecnico.nombre,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  tecnico.activo
                      ? 'Disponible para tomar órdenes'
                      : 'Inactivo · no recibe órdenes nuevas',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: esquema.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: tecnico.activo,
            onChanged: (valor) async {
              final error = await ref
                  .read(accionesTallerProvider.notifier)
                  .cambiarActivoTecnico(
                    tecnicoId: tecnico.id,
                    activo: valor,
                  );
              if (!context.mounted || error == null) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(error),
                  backgroundColor: esquema.error,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Abre la gestión de técnicos.
Future<void> abrirTecnicos(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const TecnicosScreen()),
  );
}
