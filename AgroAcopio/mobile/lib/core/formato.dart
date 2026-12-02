import 'package:intl/intl.dart';

final NumberFormat _numero2 = NumberFormat('#,##0.00', 'es');
final NumberFormat _numero3 = NumberFormat('#,##0.###', 'es');
final NumberFormat _entero = NumberFormat('#,##0', 'es');
final DateFormat _fechaCorta = DateFormat('dd/MM/yyyy');
final DateFormat _fechaHora = DateFormat('dd/MM/yyyy · HH:mm');
final DateFormat _fechaLarga = DateFormat("EEEE, d 'de' MMMM 'de' y", 'es');

/// Convierte una fecha de PocketBase ("2026-12-01 00:00:00.000Z") a hora local.
DateTime? aFecha(String? valor) {
  if (valor == null || valor.trim().isEmpty) return null;
  var texto = valor.trim();
  if (!texto.contains('T')) {
    texto = texto.replaceFirst(' ', 'T');
  }
  final tieneZona = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(texto);
  if (!tieneZona) texto = '${texto}Z';
  return DateTime.tryParse(texto)?.toLocal();
}

String fechaCorta(String? valor) {
  final fecha = aFecha(valor);
  return fecha == null ? '—' : _fechaCorta.format(fecha);
}

String fechaHora(String? valor) {
  final fecha = aFecha(valor);
  return fecha == null ? '—' : _fechaHora.format(fecha);
}

String fechaHoraLocal(DateTime fecha) => _fechaHora.format(fecha);

String fechaLarga(DateTime fecha) {
  final texto = _fechaLarga.format(fecha);
  return texto.isEmpty ? texto : texto[0].toUpperCase() + texto.substring(1);
}

String dinero(num? valor) => '\$ ${_numero2.format(valor ?? 0)}';

String kilos(num? valor) {
  if (valor == null) return '—';
  return '${_numero3.format(valor)} kg';
}

String numero(num? valor) => valor == null ? '—' : _entero.format(valor);

String porcentajeFactor(num factor) => '${(factor * 100).round()} %';

/// Fecha YYYY-MM-DD sin zona horaria (para mostrar y para el selector).
String fechaISO(DateTime fecha) {
  final mes = fecha.month.toString().padLeft(2, '0');
  final dia = fecha.day.toString().padLeft(2, '0');
  return '${fecha.year}-$mes-$dia';
}

/// Fecha de un campo `date` de PocketBase (mediodía UTC conserva el día).
String aFechaPocketBase(DateTime fecha) => '${fechaISO(fecha)} 12:00:00.000Z';

DateTime hoySinHora() {
  final ahora = DateTime.now();
  return DateTime(ahora.year, ahora.month, ahora.day);
}
