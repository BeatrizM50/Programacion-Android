import '../models/enums.dart';

/// Utilidades de formato y normalización de texto usadas por toda la app.
class Formato {
  Formato._();

  static const List<String> _dias = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  static const List<String> _meses = [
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

  static const List<String> diasCortos = [
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  /// dd/MM/yyyy
  static String fecha(DateTime d) =>
      '${_dos(d.day)}/${_dos(d.month)}/${d.year}';

  /// dd/MM
  static String fechaCorta(DateTime d) => '${_dos(d.day)}/${_dos(d.month)}';

  /// HH:mm
  static String hora(DateTime d) => '${_dos(d.hour)}:${_dos(d.minute)}';

  /// Miércoles 21 de octubre de 2026
  static String fechaLarga(DateTime d) {
    final dia = _dias[d.weekday - 1];
    return '${_capitalizar(dia)} ${d.day} de ${_meses[d.month - 1]} de ${d.year}';
  }

  /// Miércoles 21 de octubre
  static String fechaMedia(DateTime d) {
    final dia = _dias[d.weekday - 1];
    return '${_capitalizar(dia)} ${d.day} de ${_meses[d.month - 1]}';
  }

  /// Octubre 2026
  static String mesAnio(DateTime d) =>
      '${_capitalizar(_meses[d.month - 1])} ${d.year}';

  /// Nombres de los siete días de la semana para la tira de la agenda.
  static String diaSemanaCorto(DateTime d) => diasCortos[d.weekday - 1];

  /// $ 25 (sin decimales cuando el precio es entero)
  static String moneda(double valor) {
    final texto = valor == valor.roundToDouble()
        ? valor.toStringAsFixed(0)
        : valor.toStringAsFixed(2);
    return r'$ ' + texto;
  }

  /// 1 h 30 min / 45 min
  static String duracion(int minutos) {
    final h = minutos ~/ 60;
    final m = minutos % 60;
    if (h == 0) return '$m min';
    if (m == 0) return '$h h';
    return '$h h $m min';
  }

  static String _dos(int n) => n.toString().padLeft(2, '0');

  static String _capitalizar(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  /// Normaliza texto para búsquedas: minúsculas y sin acentos.
  static String normalizar(String texto) {
    const con = 'áàäâãéèëêíìïîóòöôõúùüûñç';
    const sin = 'aaaaaeeeeiiiiooooouuuunc';
    final buffer = StringBuffer();
    for (final rune in texto.toLowerCase().runes) {
      final ch = String.fromCharCode(rune);
      final idx = con.indexOf(ch);
      buffer.write(idx == -1 ? ch : sin[idx]);
    }
    return buffer.toString();
  }

  /// Rango "10:00 a 11:30".
  static String rangoHora(DateTime inicio, DateTime fin) =>
      '${hora(inicio)} a ${hora(fin)}';

  /// Compara dos fechas ignorando la hora.
  static bool mismoDia(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Fecha con la hora en cero.
  static DateTime soloFecha(DateTime d) => DateTime(d.year, d.month, d.day);
}

/// Extensiones de etiquetas de dominio usadas por las vistas.
extension EtiquetasGenero on Genero {
  String get enCortoTitulo => etiqueta;
}

extension EtiquetasEstado on EstadoTurno {
  bool get esProgramado => this == EstadoTurno.programado;
  bool get esCompletado => this == EstadoTurno.completado;
  bool get esCancelado => this == EstadoTurno.cancelado;
}
