import 'package:intl/intl.dart';

final NumberFormat _moneda = NumberFormat.currency(
  locale: 'es_ES',
  symbol: r'$',
  decimalDigits: 2,
);

final DateFormat _fechaHora = DateFormat('dd/MM/yyyy HH:mm');
final DateFormat _fecha = DateFormat('dd/MM/yyyy');

/// Formatea un valor monetario, por ejemplo `$ 1 250,50` según la configuración
/// regional disponible. Se usa un formato estable para que las capturas y la
/// interfaz sean consistentes.
String formatearMoneda(double valor) => _moneda.format(valor);

String formatearFechaHora(DateTime fecha) => _fechaHora.format(fecha.toLocal());

String formatearFecha(DateTime fecha) => _fecha.format(fecha.toLocal());

/// Devuelve "hace 3 días", "hoy", etc. para las listas.
String formatearFechaRelativa(DateTime fecha) {
  final ahora = DateTime.now();
  final diferencia = ahora.difference(fecha.toLocal());
  if (diferencia.inMinutes < 60) {
    return 'hace ${diferencia.inMinutes.clamp(1, 59)} min';
  }
  if (diferencia.inHours < 24) {
    return 'hace ${diferencia.inHours} h';
  }
  if (diferencia.inDays < 30) {
    return 'hace ${diferencia.inDays} d';
  }
  return formatearFecha(fecha);
}
