// Prueba de humo de la aplicación Turco.
//
// Verifica que la app arranca y que las cuatro secciones principales
// (Agenda, Clientes, Servicios y Estilistas) están disponibles en la barra
// de navegación inferior.

import 'package:flutter_test/flutter_test.dart';

import 'package:turco/app.dart';

void main() {
  testWidgets('La app arranca en la Agenda y muestra la navegación', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TurcoApp());
    await tester.pumpAndSettle();

    expect(find.text('Agenda'), findsWidgets);
    expect(find.text('Clientes'), findsWidgets);
    expect(find.text('Servicios'), findsWidgets);
    expect(find.text('Estilistas'), findsWidgets);
  });

  testWidgets('Se puede navegar a la sección de Clientes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TurcoApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Clientes').last);
    await tester.pumpAndSettle();

    expect(find.text('Nuevo cliente'), findsOneWidget);
  });
}
