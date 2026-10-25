import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/turco_scope.dart';
import '../../models/estilista.dart';
import '../../theme/app_theme.dart';
import '../../viewmodels/estilistas_viewmodel.dart';
import '../../widgets/avatar_inicial.dart';

/// RF6 · Lista de estilistas con cabecera plegable.
class EstilistasScreen extends StatefulWidget {
  const EstilistasScreen({super.key});

  @override
  State<EstilistasScreen> createState() => _EstilistasScreenState();
}

class _EstilistasScreenState extends State<EstilistasScreen> {
  EstilistasViewModel? _vm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _vm ??= EstilistasViewModel(TurcoScope.of(context));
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
    return Scaffold(
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) {
          final estilistas = vm.estilistas;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 220,
                backgroundColor: scheme.primary,
                foregroundColor: scheme.onPrimary,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsetsDirectional.only(
                    start: 20,
                    bottom: 44,
                  ),
                  title: Text(
                    'Estilistas',
                    style: TextStyle(
                      color: scheme.onPrimary,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  background: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 74),
                        Icon(
                          Icons.perm_contact_calendar_outlined,
                          size: 34,
                          color: scheme.onPrimary,
                        ),
                        const Spacer(),
                        Text(
                          vm.resumenEncabezado,
                          style: TextStyle(
                            color: scheme.onPrimary.withValues(alpha: 0.9),
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    childCount: estilistas.length,
                    (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _TarjetaEstilista(
                        estilista: estilistas[index],
                        viewModel: vm,
                        onTap: () => context.go(
                          '/agenda?estilista=${estilistas[index].id}',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TarjetaEstilista extends StatelessWidget {
  const _TarjetaEstilista({
    required this.estilista,
    required this.viewModel,
    required this.onTap,
  });

  final Estilista estilista;
  final EstilistasViewModel viewModel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colores = context.turco;
    final texto = Theme.of(context).textTheme;
    final categorias = viewModel
        .serviciosPorCategoria(estilista)
        .keys
        .toList();
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 10, 14),
          child: Row(
            children: [
              AvatarInicial(
                nombre: estilista.nombre,
                fondo: colores.avatarMujer,
                texto: colores.avatarTexto,
                radio: 30,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      estilista.nombre,
                      style: texto.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final categoria in categorias)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: scheme.outline),
                            ),
                            child: Text(
                              categoria,
                              style: texto.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      viewModel.resumenTurnos(estilista),
                      style: texto.bodyMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
