import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Avatar circular con la inicial del nombre.
class AvatarInicial extends StatelessWidget {
  const AvatarInicial({
    super.key,
    required this.nombre,
    this.fondo,
    this.texto,
    this.radio = 28,
  });

  final String nombre;
  final Color? fondo;
  final Color? texto;
  final double radio;

  @override
  Widget build(BuildContext context) {
    final colores = context.turco;
    final recortado = nombre.trim();
    final inicial = recortado.isEmpty
        ? '?'
        : recortado.substring(0, 1).toUpperCase();
    return CircleAvatar(
      radius: radio,
      backgroundColor: fondo ?? colores.avatarMujer,
      child: Text(
        inicial,
        style: TextStyle(
          color: texto ?? colores.avatarTexto,
          fontWeight: FontWeight.w700,
          fontSize: radio * 0.72,
        ),
      ),
    );
  }
}
