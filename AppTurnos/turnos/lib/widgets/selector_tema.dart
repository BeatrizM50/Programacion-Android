import 'package:flutter/material.dart';

import '../viewmodels/tema_viewmodel.dart';

/// Hoja inferior para elegir Sistema, Claro u Oscuro.
Future<void> mostrarSelectorTema(
  BuildContext context,
  TemaViewModel viewModel,
) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    builder: (ctx) => ListenableBuilder(
      listenable: viewModel,
      builder: (ctx, _) {
        final scheme = Theme.of(ctx).colorScheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 4),
              for (final modo in ThemeMode.values)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  leading: Icon(TemaViewModel.icono(modo), color: scheme.onSurface),
                  title: Text(
                    TemaViewModel.etiqueta(modo),
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  trailing: viewModel.modo == modo
                      ? Icon(Icons.check, color: scheme.primary)
                      : null,
                  onTap: () {
                    viewModel.cambiar(modo);
                    Navigator.of(ctx).pop();
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    ),
  );
}
