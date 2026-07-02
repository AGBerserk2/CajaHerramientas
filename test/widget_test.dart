import 'package:flutter_test/flutter_test.dart';

import 'package:tarea6_movil/main.dart';

void main() {
  testWidgets('Home screen shows the toolbox title', (WidgetTester tester) async {
    await tester.pumpWidget(const ToolboxApp());

    expect(find.text('Caja de Herramientas'), findsWidgets);
  });
}
