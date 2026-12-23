import 'package:freight/data/favorites.dart';
import 'package:freight/data/accounts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freight/app/router/router.dart';
import 'package:freight/data/repository.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Фильтр по городу и пустая выдача', (t) async {
    await t.pumpWidget(
      MainApp(
        DemoTrips(),
        DemoAccounts()..email = 'demo@example.test',
        DemoFavorites(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Чебоксары → Казань'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Ягоды');
    await t.pumpAndSettle();
    expect(find.text('Самара → Ульяновск'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'нет такого города');
    await t.pumpAndSettle();
    expect(find.textContaining('Ничего'), findsOneWidget);
  });
  testWidgets('Детали второго рейса и возврат', (t) async {
    await t.pumpWidget(
      MainApp(
        DemoTrips(),
        DemoAccounts()..email = 'demo@example.test',
        DemoFavorites(),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Казань → Самара'));
    await t.pumpAndSettle();
    expect(find.textContaining('температуру'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Грузовые рейсы'), findsOneWidget);
  });

  testWidgets('Регистрация, выход, неверный пароль и повторный вход', (
    t,
  ) async {
    await t.pumpWidget(MainApp(DemoTrips(), DemoAccounts(), DemoFavorites()));
    await t.pumpAndSettle();
    await t.tap(find.text('Создать аккаунт'));
    await t.pumpAndSettle();
    await sign(t, '123456');
    expect(find.text('Грузовые рейсы'), findsOneWidget);
    await t.tap(find.byTooltip('Выйти'));
    await t.pumpAndSettle();
    await sign(t, '654321');
    expect(find.text('Неверная почта или пароль'), findsOneWidget);
    await sign(t, '123456');
    expect(find.text('Чебоксары → Казань'), findsOneWidget);
  });

  testWidgets('Добавление и удаление из избранного на экране телефона', (
    t,
  ) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final store = DemoFavorites();
    await t.pumpWidget(
      MainApp(DemoTrips(), DemoAccounts()..email = 'user', store),
    );
    await t.pumpAndSettle();
    Future<void> tap(String text) async {
      await t.ensureVisible(find.text(text).last);
      await t.tap(find.text(text).last);
      await t.pumpAndSettle();
    }

    await tap('Казань → Самара');
    await tap('В избранное');
    expect(await store.list('user'), {2});
    expect(await store.list('other'), isEmpty);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Избранное'));
    await t.pumpAndSettle();
    expect(find.text('Чебоксары → Казань'), findsNothing);
    await tap('Казань → Самара');
    await tap('Убрать из избранного');
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('В избранном пока нет рейсов'), findsOneWidget);
  });
}

Future<void> sign(WidgetTester t, String pass) async {
  await t.enterText(find.byKey(const Key('email')), 'demo@example.test');
  await t.enterText(find.byKey(const Key('password')), pass);
  await t.ensureVisible(find.byKey(const Key('submit')));
  await t.tap(find.byKey(const Key('submit')));
  await t.pumpAndSettle();
}
