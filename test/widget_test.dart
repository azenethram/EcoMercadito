
import 'package:flutter_test/flutter_test.dart';
import 'package:ecomercadito/main.dart';

void main() {
  testWidgets('Prueba de inicio de EcoMercadito',
      (WidgetTester tester) async {

    await tester.pumpWidget(const EcoMercaditoApp());

    expect(find.text('EcoMercadito'), findsOneWidget);

    expect(
      find.text('Compra cerca, apoya lo local.'),
      findsOneWidget,
    );
  });
}
