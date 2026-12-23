import 'package:flutter_test/flutter_test.dart';
import 'package:freight/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Фильтр по городу и пустая выдача', (t) async {
    await t.pumpWidget(const MainApp());
    expect(find.text('Чебоксары → Казань'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Ягоды');
    await t.pumpAndSettle();
    expect(find.text('Самара → Ульяновск'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'нет такого города');
    await t.pumpAndSettle();
    expect(find.textContaining('Ничего'), findsOneWidget);
  });
}
