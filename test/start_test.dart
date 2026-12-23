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
  testWidgets('Детали второго рейса и возврат', (t) async {
    await t.pumpWidget(const MainApp());
    await t.tap(find.text('Казань → Самара'));
    await t.pumpAndSettle();
    expect(find.textContaining('температуру'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Грузовые рейсы'), findsOneWidget);
  });
}
