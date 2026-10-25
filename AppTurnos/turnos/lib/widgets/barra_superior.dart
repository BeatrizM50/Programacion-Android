import 'package:flutter/material.dart';

/// Barra superior de la Agenda: logo, título y botón de tema.
class BarraSuperiorTurco extends StatelessWidget {
  const BarraSuperiorTurco({super.key, required this.onTema});

  final VoidCallback onTema;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(Icons.content_cut, color: scheme.onPrimary, size: 25),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Turco',
            style: texto.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ),
          ),
        ),
        IconButton(
          onPressed: onTema,
          tooltip: 'Cambiar tema',
          icon: Image.asset(
            Theme.of(context).brightness == Brightness.dark
                ? 'assets/iconos/tema_oscuro.png'
                : 'assets/iconos/tema_claro.png',
            width: 26,
            height: 26,
            filterQuality: FilterQuality.high,
          ),
        ),
      ],
    );
  }
}
