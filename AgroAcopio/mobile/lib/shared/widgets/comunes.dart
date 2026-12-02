import 'package:flutter/material.dart';

import '../../core/estados.dart';
import '../../core/formato.dart';

class PantallaCarga extends StatelessWidget {
  const PantallaCarga({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.agriculture, size: 56, color: scheme.primary),
            ),
            const SizedBox(height: 20),
            Text(
              'AgroAcopio',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Centro de acopio agropecuario',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 28),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class EstadoBadge extends StatelessWidget {
  const EstadoBadge({super.key, required this.estado, this.compacto = false});

  final String estado;
  final bool compacto;

  static const Map<String, Color> colores = {
    'anunciado': Color(0xFF1565C0),
    'recibido': Color(0xFF00838F),
    'en_control': Color(0xFFEF6C00),
    'aceptado': Color(0xFF2E7D32),
    'rechazado': Color(0xFFC62828),
    'cancelado': Color(0xFF616161),
  };

  @override
  Widget build(BuildContext context) {
    final color = colores[estado] ?? Colors.grey;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compacto ? 8 : 10,
        vertical: compacto ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        etiquetaEstado(estado),
        style: TextStyle(
          color: color,
          fontSize: compacto ? 11 : 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class AvisoOffline extends StatelessWidget {
  const AvisoOffline({super.key, this.ultimaSincronizacion, this.mensaje});

  final DateTime? ultimaSincronizacion;
  final String? mensaje;

  @override
  Widget build(BuildContext context) {
    const tinta = Color(0xFF7A5B12);
    return Container(
      width: double.infinity,
      color: const Color(0xFFFFF3CD),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.cloud_off, size: 20, color: tinta),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mensaje ?? 'Sin conexión. Se muestran los últimos datos guardados en el teléfono.',
                  style: const TextStyle(
                    color: tinta,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (ultimaSincronizacion != null)
                  Text(
                    'Última actualización: ${fechaHoraLocal(ultimaSincronizacion!)}',
                    style: const TextStyle(color: tinta, fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EstadoVacio extends StatelessWidget {
  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
  });

  final IconData icono;
  final String titulo;
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 56, color: scheme.outline),
            const SizedBox(height: 16),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class TarjetaDato extends StatelessWidget {
  const TarjetaDato({
    super.key,
    required this.etiqueta,
    required this.valor,
    this.icono,
    this.color,
  });

  final String etiqueta;
  final String valor;
  final IconData? icono;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icono != null) ...[
          Icon(icono, size: 18, color: color ?? scheme.primary),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                etiqueta,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Text(
                valor,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
