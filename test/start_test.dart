import 'package:flutter_test/flutter_test.dart';
import 'package:freight/main.dart';

void main() {
  testWidgets('Начальный экран', (t) async {
    await t.pumpWidget(const MainApp());
    expect(find.text('Hello World!'), findsOneWidget);
  });
}
