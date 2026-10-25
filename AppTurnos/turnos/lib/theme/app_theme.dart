import 'package:flutter/material.dart';

/// Colores propios de la app que no existen en el [ColorScheme] de Material 3
/// (colores de estado, de las tarjetas de servicio y de los avatares).
///
/// Se definen aquí y se leen con `Theme.of(context).extension<TurcoColores>()!`
/// para no repetir valores sueltos en los widgets.
@immutable
class TurcoColores extends ThemeExtension<TurcoColores> {
  const TurcoColores({
    required this.estadoProgramadoFondo,
    required this.estadoProgramadoTexto,
    required this.estadoCompletadoFondo,
    required this.estadoCompletadoTexto,
    required this.estadoCanceladoFondo,
    required this.estadoCanceladoTexto,
    required this.barraProgramado,
    required this.barraCompletado,
    required this.barraCancelado,
    required this.ingreso,
    required this.avatarMujer,
    required this.avatarHombre,
    required this.avatarTexto,
    required this.servicioFondo,
    required this.servicioIcono,
    required this.sobreSuperficie,
  });

  final Color estadoProgramadoFondo;
  final Color estadoProgramadoTexto;
  final Color estadoCompletadoFondo;
  final Color estadoCompletadoTexto;
  final Color estadoCanceladoFondo;
  final Color estadoCanceladoTexto;
  final Color barraProgramado;
  final Color barraCompletado;
  final Color barraCancelado;
  final Color ingreso;
  final Color avatarMujer;
  final Color avatarHombre;
  final Color avatarTexto;
  final Color servicioFondo;
  final Color servicioIcono;
  final Color sobreSuperficie;

  static const claro = TurcoColores(
    estadoProgramadoFondo: Color(0xFF9EF2E4),
    estadoProgramadoTexto: Color(0xFF00201C),
    estadoCompletadoFondo: Color(0xFFCDE5FF),
    estadoCompletadoTexto: Color(0xFF001D32),
    estadoCanceladoFondo: Color(0xFFFFDAD6),
    estadoCanceladoTexto: Color(0xFF410002),
    barraProgramado: Color(0xFF006A60),
    barraCompletado: Color(0xFF456179),
    barraCancelado: Color(0xFFBA1A1A),
    ingreso: Color(0xFF006A60),
    avatarMujer: Color(0xFF9EF2E4),
    avatarHombre: Color(0xFFCDE5FF),
    avatarTexto: Color(0xFF00201C),
    servicioFondo: Color(0xFF9EF2E4),
    servicioIcono: Color(0xFF006A60),
    sobreSuperficie: Color(0xFF161D1C),
  );

  static const oscuro = TurcoColores(
    estadoProgramadoFondo: Color(0xFF005047),
    estadoProgramadoTexto: Color(0xFF74F8E5),
    estadoCompletadoFondo: Color(0xFF2D4A62),
    estadoCompletadoTexto: Color(0xFFCDE5FF),
    estadoCanceladoFondo: Color(0xFF93000A),
    estadoCanceladoTexto: Color(0xFFFFDAD6),
    barraProgramado: Color(0xFF53DBC9),
    barraCompletado: Color(0xFFADCAE6),
    barraCancelado: Color(0xFFFFB4AB),
    ingreso: Color(0xFF53DBC9),
    avatarMujer: Color(0xFF005047),
    avatarHombre: Color(0xFF2D4A62),
    avatarTexto: Color(0xFF74F8E5),
    servicioFondo: Color(0xFF005047),
    servicioIcono: Color(0xFF53DBC9),
    sobreSuperficie: Color(0xFFDDE4E2),
  );

  @override
  TurcoColores copyWith({
    Color? estadoProgramadoFondo,
    Color? estadoProgramadoTexto,
    Color? estadoCompletadoFondo,
    Color? estadoCompletadoTexto,
    Color? estadoCanceladoFondo,
    Color? estadoCanceladoTexto,
    Color? barraProgramado,
    Color? barraCompletado,
    Color? barraCancelado,
    Color? ingreso,
    Color? avatarMujer,
    Color? avatarHombre,
    Color? avatarTexto,
    Color? servicioFondo,
    Color? servicioIcono,
    Color? sobreSuperficie,
  }) => TurcoColores(
    estadoProgramadoFondo: estadoProgramadoFondo ?? this.estadoProgramadoFondo,
    estadoProgramadoTexto: estadoProgramadoTexto ?? this.estadoProgramadoTexto,
    estadoCompletadoFondo: estadoCompletadoFondo ?? this.estadoCompletadoFondo,
    estadoCompletadoTexto: estadoCompletadoTexto ?? this.estadoCompletadoTexto,
    estadoCanceladoFondo: estadoCanceladoFondo ?? this.estadoCanceladoFondo,
    estadoCanceladoTexto: estadoCanceladoTexto ?? this.estadoCanceladoTexto,
    barraProgramado: barraProgramado ?? this.barraProgramado,
    barraCompletado: barraCompletado ?? this.barraCompletado,
    barraCancelado: barraCancelado ?? this.barraCancelado,
    ingreso: ingreso ?? this.ingreso,
    avatarMujer: avatarMujer ?? this.avatarMujer,
    avatarHombre: avatarHombre ?? this.avatarHombre,
    avatarTexto: avatarTexto ?? this.avatarTexto,
    servicioFondo: servicioFondo ?? this.servicioFondo,
    servicioIcono: servicioIcono ?? this.servicioIcono,
    sobreSuperficie: sobreSuperficie ?? this.sobreSuperficie,
  );

  @override
  TurcoColores lerp(ThemeExtension<TurcoColores>? other, double t) {
    if (other is! TurcoColores) return this;
    return TurcoColores(
      estadoProgramadoFondo: Color.lerp(
        estadoProgramadoFondo,
        other.estadoProgramadoFondo,
        t,
      )!,
      estadoProgramadoTexto: Color.lerp(
        estadoProgramadoTexto,
        other.estadoProgramadoTexto,
        t,
      )!,
      estadoCompletadoFondo: Color.lerp(
        estadoCompletadoFondo,
        other.estadoCompletadoFondo,
        t,
      )!,
      estadoCompletadoTexto: Color.lerp(
        estadoCompletadoTexto,
        other.estadoCompletadoTexto,
        t,
      )!,
      estadoCanceladoFondo: Color.lerp(
        estadoCanceladoFondo,
        other.estadoCanceladoFondo,
        t,
      )!,
      estadoCanceladoTexto: Color.lerp(
        estadoCanceladoTexto,
        other.estadoCanceladoTexto,
        t,
      )!,
      barraProgramado: Color.lerp(barraProgramado, other.barraProgramado, t)!,
      barraCompletado: Color.lerp(barraCompletado, other.barraCompletado, t)!,
      barraCancelado: Color.lerp(barraCancelado, other.barraCancelado, t)!,
      ingreso: Color.lerp(ingreso, other.ingreso, t)!,
      avatarMujer: Color.lerp(avatarMujer, other.avatarMujer, t)!,
      avatarHombre: Color.lerp(avatarHombre, other.avatarHombre, t)!,
      avatarTexto: Color.lerp(avatarTexto, other.avatarTexto, t)!,
      servicioFondo: Color.lerp(servicioFondo, other.servicioFondo, t)!,
      servicioIcono: Color.lerp(servicioIcono, other.servicioIcono, t)!,
      sobreSuperficie: Color.lerp(sobreSuperficie, other.sobreSuperficie, t)!,
    );
  }
}

/// Tema global claro y oscuro de la aplicación.
///
/// Los colores, la tipografía (Poppins) y los radios salen de la guía de
/// estilos del diseño de referencia.
class AppTheme {
  AppTheme._();

  /// Semilla del tema. El resto de tonos se fija de forma explícita para
  /// coincidir con la paleta del diseño.
  static const Color _semilla = Color(0xFF00695C);

  /// Familia tipográfica del diseño.
  static const String _fuente = 'Poppins';

  /// Radio de las tarjetas del diseño.
  static const double _radioTarjeta = 16;

  /// Radio de los campos y botones del diseño.
  static const double _radioCampo = 12;

  /// Radio de los chips del diseño.
  static const double _radioChip = 8;

  static ThemeData claro() => _construir(Brightness.light);
  static ThemeData oscuro() => _construir(Brightness.dark);

  static ThemeData _construir(Brightness brightness) {
    final esOscuro = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(
      seedColor: _semilla,
      brightness: brightness,
    );

    final scheme = esOscuro
        ? base.copyWith(
            primary: const Color(0xFF53DBC9),
            onPrimary: const Color(0xFF00372E),
            primaryContainer: const Color(0xFF005047),
            onPrimaryContainer: const Color(0xFF74F8E5),
            secondary: const Color(0xFF53DBC9),
            onSecondary: const Color(0xFF00372E),
            secondaryContainer: const Color(0xFF314B47),
            onSecondaryContainer: const Color(0xFFCCE8E2),
            tertiary: const Color(0xFFADCAE6),
            onTertiary: const Color(0xFF17314B),
            tertiaryContainer: const Color(0xFF314B47),
            onTertiaryContainer: const Color(0xFFCCE8E2),
            surface: const Color(0xFF0E1514),
            onSurface: const Color(0xFFDDE4E2),
            surfaceContainerLowest: const Color(0xFF090F0E),
            surfaceContainerLow: const Color(0xFF161C1B),
            surfaceContainer: const Color(0xFF1A2120),
            surfaceContainerHigh: const Color(0xFF232B2A),
            surfaceContainerHighest: const Color(0xFF2C3534),
            onSurfaceVariant: const Color(0xFFBEC9C6),
            outline: const Color(0xFF899390),
            outlineVariant: const Color(0xFF3F4947),
            inverseSurface: const Color(0xFFDDE4E2),
            onInverseSurface: const Color(0xFF2B3231),
            error: const Color(0xFFFFB4AB),
            onError: const Color(0xFF690005),
            errorContainer: const Color(0xFF93000A),
            onErrorContainer: const Color(0xFFFFDAD6),
          )
        : base.copyWith(
            primary: const Color(0xFF006A60),
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFF9EF2E4),
            onPrimaryContainer: const Color(0xFF00201C),
            secondary: const Color(0xFF006A60),
            onSecondary: Colors.white,
            secondaryContainer: const Color(0xFFCCE8E2),
            onSecondaryContainer: const Color(0xFF05201C),
            tertiary: const Color(0xFF456179),
            onTertiary: Colors.white,
            tertiaryContainer: const Color(0xFFCCE8E2),
            onTertiaryContainer: const Color(0xFF05201C),
            surface: const Color(0xFFF4FBF9),
            onSurface: const Color(0xFF161D1C),
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: const Color(0xFFEFF5F4),
            surfaceContainer: const Color(0xFFE9EFED),
            surfaceContainerHigh: const Color(0xFFE3EAE8),
            surfaceContainerHighest: const Color(0xFFDCE4E2),
            onSurfaceVariant: const Color(0xFF3F4947),
            outline: const Color(0xFF6F7977),
            outlineVariant: const Color(0xFFBEC9C6),
            inverseSurface: const Color(0xFF2B3231),
            onInverseSurface: const Color(0xFFF4FBF9),
            error: const Color(0xFFBA1A1A),
            onError: Colors.white,
            errorContainer: const Color(0xFFFFDAD6),
            onErrorContainer: const Color(0xFF410002),
          );

    final colores = esOscuro ? TurcoColores.oscuro : TurcoColores.claro;
    final texto = ThemeData(brightness: brightness).textTheme.apply(
      fontFamily: _fuente,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [colores],
      textTheme: texto.apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: texto.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
          fontFamily: _fuente,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radioTarjeta),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        labelStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontFamily: _fuente,
        ),
        hintStyle: TextStyle(
          color: scheme.outline,
          fontFamily: _fuente,
        ),
        border: _borde(scheme.outline),
        enabledBorder: _borde(scheme.outline),
        focusedBorder: _borde(scheme.primary, ancho: 2),
        errorBorder: _borde(scheme.error, ancho: 2),
        focusedErrorBorder: _borde(scheme.error, ancho: 2),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(0, 52),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            fontFamily: _fuente,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(0, 52),
          side: BorderSide(color: scheme.outline),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            fontFamily: _fuente,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: _fuente,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radioTarjeta),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: scheme.secondaryContainer,
        checkmarkColor: scheme.onSecondaryContainer,
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
          fontFamily: _fuente,
        ),
        secondaryLabelStyle: TextStyle(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w500,
          fontFamily: _fuente,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radioChip),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.secondaryContainer;
            }
            return Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onSecondaryContainer;
            }
            return scheme.onSurface;
          }),
          iconColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onSecondaryContainer;
            }
            return scheme.onSurface;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outline)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
              fontFamily: _fuente,
            ),
          ),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedItemColor: scheme.onSurface,
        unselectedItemColor: scheme.onSurfaceVariant,
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontFamily: _fuente,
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w500,
          fontFamily: _fuente,
        ),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        height: 72,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            fontSize: 12,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
            fontFamily: _fuente,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.onSecondaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2B3231),
        contentTextStyle: const TextStyle(
          color: Color(0xFFF4FBF9),
          fontSize: 15,
          fontFamily: _fuente,
        ),
        actionTextColor: const Color(0xFF74F8E5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titleTextStyle: texto.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
          fontFamily: _fuente,
        ),
      ),
      listTileTheme: ListTileThemeData(
        textColor: scheme.onSurface,
        iconColor: scheme.onSurfaceVariant,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      splashFactory: InkSparkle.splashFactory,
    );
  }

  static OutlineInputBorder _borde(Color color, {double ancho = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radioCampo),
        borderSide: BorderSide(color: color, width: ancho),
      );
}

/// Acceso rápido a los colores propios del tema.
extension TurcoColoresContext on BuildContext {
  TurcoColores get turco => Theme.of(this).extension<TurcoColores>()!;
}
