import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:el_piston/db/database.dart';
import 'package:el_piston/screens/client_detail_screen.dart';
import 'package:el_piston/screens/home_shell.dart';
import 'package:el_piston/screens/order_detail_screen.dart';
import 'package:el_piston/screens/vehicle_detail_screen.dart';
import 'package:el_piston/state/app_state.dart';
import 'package:el_piston/theme.dart';
import 'package:el_piston/widgets/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 11, 6, 21, 15);
final _boundaryKey = GlobalKey();

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    inter.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
  }
  await inter.load();
  final barlow = FontLoader('Barlow Condensed');
  for (final weight in ['SemiBold', 'Bold', 'ExtraBold']) {
    barlow.addFont(rootBundle.load('assets/fonts/BarlowCondensed-$weight.ttf'));
  }
  await barlow.load();
}

Future<AppState> _state() async {
  final db = AppDatabase(NativeDatabase.memory(), _now);
  final state = AppState(db: db, now: _now);
  await state.load();
  return state;
}

Widget _app(AppState state, Widget home) {
  return RepaintBoundary(
    key: _boundaryKey,
    child: AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: home,
      ),
    ),
  );
}

Future<void> _pumpAt(
  WidgetTester tester,
  AppState state,
  Widget home, {
  double height = 844,
}) async {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = Size(780, height * 2);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_app(state, home));
  await tester.pumpAndSettle();
}

Future<double> _fullHeight(WidgetTester tester) async {
  final scrollable = find.byType(Scrollable).first;
  final scrollableState = tester.state<ScrollableState>(scrollable);
  final position = scrollableState.position;
  return 48 + position.viewportDimension + position.maxScrollExtent;
}

Future<void> _capture(WidgetTester tester, String name) async {
  final boundary =
      _boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('capturas/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
}

Future<void> _screenShot(
  WidgetTester tester,
  AppState state,
  Widget home,
  String name,
) async {
  await _pumpAt(tester, state, home);
  final height = await _fullHeight(tester);
  await _pumpAt(tester, state, home, height: height);
  await _capture(tester, name);
}

void main() {
  setUpAll(() async {
    await _loadFonts();
  });

  late AppState state;

  setUp(() async {
    state = await _state();
  });

  tearDown(() async {
    await state.db.close();
  });

  testWidgets('01 panel', (tester) async {
    await _screenShot(tester, state, const HomeShell(), '01-panel');
  });

  testWidgets('02 ordenes', (tester) async {
    await _screenShot(
        tester, state, const HomeShell(initialTab: 'ordenes'), '02-ordenes');
  });

  testWidgets('03 orden detalle', (tester) async {
    final order = state.orders.firstWhere((o) => o.folio == 'ORD-2026-001');
    await _screenShot(
      tester,
      state,
      OrderDetailScreen(orderId: order.id),
      '03-orden-detalle',
    );
  });

  testWidgets('04 clientes', (tester) async {
    await _screenShot(
        tester, state, const HomeShell(initialTab: 'clientes'), '04-clientes');
  });

  testWidgets('05 cliente detalle', (tester) async {
    final client = state.clients.firstWhere((c) => c.nombre == 'María Fernández');
    await _screenShot(
      tester,
      state,
      ClientDetailScreen(clientId: client.id),
      '05-cliente-detalle',
    );
  });

  testWidgets('06 vehiculos', (tester) async {
    await _screenShot(tester, state, const HomeShell(initialTab: 'vehiculos'),
        '06-vehiculos');
  });

  testWidgets('07 vehiculo detalle', (tester) async {
    final vehicle = state.vehicles.firstWhere((v) => v.placa == 'SJ-4821');
    await _screenShot(
      tester,
      state,
      VehicleDetailScreen(vehicleId: vehicle.id),
      '07-vehiculo-detalle',
    );
  });

  testWidgets('08 inventario', (tester) async {
    await _screenShot(tester, state, const HomeShell(initialTab: 'inventario'),
        '08-inventario');
  });

  testWidgets('09 mecanicos', (tester) async {
    await _screenShot(tester, state, const HomeShell(initialTab: 'mecanicos'),
        '09-mecanicos');
  });

  testWidgets('10 reportes', (tester) async {
    await _screenShot(tester, state, const HomeShell(initialTab: 'reportes'),
        '10-reportes');
  });

  testWidgets('11 menu lateral', (tester) async {
    await _pumpAt(tester, state, const HomeShell());
    await tester.tap(find.byIcon(Icons.menu_rounded).first);
    await tester.pumpAndSettle();
    await _capture(tester, '11-menu-lateral');
  });
}
