import 'package:flutter/material.dart';

import 'db/database.dart';
import 'screens/home_shell.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'widgets/ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  final state = AppState(db: db);
  await state.load();
  runApp(ElPistonApp(state: state));
}

class ElPistonApp extends StatelessWidget {
  const ElPistonApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'El Pistón',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeShell(),
      ),
    );
  }
}
