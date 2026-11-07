import 'package:flutter/material.dart';

/// Paleta y tipografía del taller (extraídas de las pantallas de referencia).
class C {
  static const bg = Color(0xFFF4F3F0);
  static const bgTop = Color(0xFFFBFAF7);
  static const bgBottom = Color(0xFFF1EFEA);
  static const surface = Color(0xFFFFFFFF);
  static const surface2 = Color(0xFFFAF9F7);
  static const surface3 = Color(0xFFF6F4F0);
  static const line = Color(0xFFE7E4DF);
  static const lineSoft = Color(0xFFF0EDE7);
  static const ink = Color(0xFF17171A);
  static const ink2 = Color(0xFF3C3C41);
  static const muted = Color(0xFF74747A);
  static const muted2 = Color(0xFF9A9AA0);
  static const red = Color(0xFFD8232A);
  static const red2 = Color(0xFFC01B23);
  static const redInk = Color(0xFFC2202B);
  static const redSoft = Color(0xFFFBEAEB);
  static const redSoft2 = Color(0xFFFDF3F3);
  static const blue = Color(0xFF2F6BFF);
  static const blueSoft = Color(0xFFEAF1FF);
  static const purple = Color(0xFF7A3FE4);
  static const purpleSoft = Color(0xFFF2ECFF);
  static const amber = Color(0xFFDD8A06);
  static const amberSoft = Color(0xFFFDF1DD);
  static const amberInk = Color(0xFF9A6700);
  static const green = Color(0xFF0E8A5F);
  static const greenSoft = Color(0xFFE5F5EE);
  static const grey = Color(0xFF71717A);
  static const greySoft = Color(0xFFF1F0ED);

  static const cardShadow = [
    BoxShadow(color: Color(0x0A221C12), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x08221C12), blurRadius: 22, offset: Offset(0, 12)),
  ];

  static const radius = 12.0;
  static const radiusSm = 10.0;
}

const String kInter = 'Inter';
const String kBarlow = 'Barlow Condensed';

TextStyle inter(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = C.ink,
  double? height,
  double? letterSpacing,
  TextDecoration? decoration,
  FontStyle? fontStyle,
}) {
  return TextStyle(
    fontFamily: kInter,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    decoration: decoration,
    fontStyle: fontStyle,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

TextStyle barlow(
  double size, {
  FontWeight weight = FontWeight.w800,
  Color color = C.ink,
  double? height,
  double? letterSpacing,
}) {
  return TextStyle(
    fontFamily: kBarlow,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    leadingDistribution: TextLeadingDistribution.even,
  );
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: kInter,
    scaffoldBackgroundColor: C.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: C.red,
      primary: C.red,
      surface: C.surface,
      brightness: Brightness.light,
    ),
  );
  return base.copyWith(
    splashFactory: InkSparkle.splashFactory,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: C.red,
      selectionColor: Color(0x33D8232A),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF1B1B1E),
      contentTextStyle: inter(11.5, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      elevation: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: C.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: C.surface,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: C.red,
      headerForegroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/// Fondo con el degradado suave de las capturas.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [C.bgTop, C.bg, C.bgBottom],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: child,
    );
  }
}
