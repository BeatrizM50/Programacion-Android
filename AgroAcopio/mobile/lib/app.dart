import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/auth/identificacion_page.dart';
import 'features/shell/home_shell.dart';
import 'shared/theme/tema.dart';
import 'shared/widgets/comunes.dart';
import 'state/providers.dart';

class AgroAcopioApp extends ConsumerStatefulWidget {
  const AgroAcopioApp({super.key});

  @override
  ConsumerState<AgroAcopioApp> createState() => _AgroAcopioAppState();
}

class _AgroAcopioAppState extends ConsumerState<AgroAcopioApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() => ref.read(sessionProvider.notifier).iniciar());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(sessionProvider.notifier).reanudar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroAcopio',
      debugShowCheckedModeBanner: false,
      theme: construirTema(),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const RaizPage(),
    );
  }
}

/// Decide qué pantalla mostrar según la sesión guardada.
class RaizPage extends ConsumerWidget {
  const RaizPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);

    if (session.cargando) {
      return const PantallaCarga();
    }
    if (!session.autenticado) {
      return const IdentificacionPage();
    }
    return const HomeShell();
  }
}
