const _meses = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

const _mesesCortos = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

const _dias = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];

String money(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(' ');
    buf.write(digits[i]);
  }
  return '${negative ? '−' : ''}\$${buf.toString()}';
}

String moneyShort(int value) {
  if (value >= 1000000) {
    final m = value / 1000000;
    return '\$${m.toStringAsFixed(m.truncateToDouble() == m ? 0 : 1)} M';
  }
  if (value >= 1000) {
    final k = value / 1000;
    return '\$${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)} mil';
  }
  return money(value);
}

String two(int n) => n.toString().padLeft(2, '0');

String km(int value) {
  final digits = value.toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(' ');
    buf.write(digits[i]);
  }
  return buf.toString();
}

String dateShort(DateTime d) => '${two(d.day)} ${_mesesCortos[d.month - 1]}';
String dateShortPlain(DateTime d) => '${d.day} ${_mesesCortos[d.month - 1]}';
String dateDash(DateTime d) => '${two(d.day)}-${_mesesCortos[d.month - 1]}';
String dateMedium(DateTime d) => '${d.day} ${_mesesCortos[d.month - 1]} ${d.year}';
String dateMediumLong(DateTime d) => '${d.day} de ${_meses[d.month - 1]} de ${d.year}';
String dateFull(DateTime d) =>
    '${_dias[d.weekday - 1]}, ${d.day} de ${_meses[d.month - 1]} de ${d.year}';
String monthName(DateTime d) => _meses[d.month - 1];
String monthShort(DateTime d) => _mesesCortos[d.month - 1];

String inputDate(DateTime d) => '${two(d.day)}/${two(d.month)}/${d.year}';

String timeMedium(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final suffix = d.hour >= 12 ? 'p. m.' : 'a. m.';
  return '$h:${two(d.minute)} $suffix';
}

int daysBetweenDates(DateTime a, DateTime b) {
  final aa = DateTime(a.year, a.month, a.day);
  final bb = DateTime(b.year, b.month, b.day);
  return bb.difference(aa).inDays;
}

String relativeDay(DateTime date, DateTime now) {
  final diff = daysBetweenDates(date, now);
  if (diff == 0) return 'Hoy';
  if (diff == 1) return 'Ayer';
  if (diff > 1 && diff <= 6) return 'Hace $diff días';
  if (diff < 0) return 'En ${-diff} días';
  return dateMedium(date);
}

/// Etiqueta de la lista de órdenes: "Hoy · 06-nov" / "28 oct 2026 · 28-oct".
String orderDateLabel(DateTime date, DateTime now) {
  final diff = daysBetweenDates(date, now);
  if (diff >= 0 && diff <= 6) {
    final rel = diff == 0 ? 'Hoy' : (diff == 1 ? 'Ayer' : 'Hace $diff días');
    return '$rel · ${dateDash(date)}';
  }
  return '${dateMedium(date)} · ${dateDash(date)}';
}

String orderAgeEyebrow(DateTime date, DateTime now) {
  final diff = daysBetweenDates(date, now);
  if (diff <= 0) return 'HOY';
  if (diff == 1) return 'AYER';
  return 'HACE $diff DÍAS';
}

String initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((e) => e.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) {
    final p = parts.first;
    return (p.length >= 2 ? p.substring(0, 2) : p).toUpperCase();
  }
  return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
      .toUpperCase();
}

String capitalize(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1);
}

String greeting(DateTime now) {
  if (now.hour < 12) return 'Buenos días';
  if (now.hour < 19) return 'Buenas tardes';
  return 'Buenas noches';
}

String plural(int n, String one, String many) => n == 1 ? one : many;
