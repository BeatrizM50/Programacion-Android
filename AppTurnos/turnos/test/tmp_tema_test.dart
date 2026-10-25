import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:turco/app.dart';

void main() {
  testWidgets('captura tema claro y oscuro', (tester) async {
    await tester.pumpWidget(const RepaintBoundary(child: TurcoApp()));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('tmp_claro.png'),
    );

    await tester.tap(find.byTooltip('Cambiar tema'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('tmp_oscuro.png'),
    );
  });
}
