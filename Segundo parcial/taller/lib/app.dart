import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme/app_theme.dart';
import 'viewmodels/tema_viewmodel.dart';
import 'views/home_shell.dart';

class TallerApp extends ConsumerWidget {
  const TallerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modoTema = ref.watch(temaProvider);

    return MaterialApp(
      title: 'Taller',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      darkTheme: AppTheme.oscuro,
      themeMode: modoTema,
      home: const HomeShell(),
    );
  }
}
