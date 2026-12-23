# Грузовые рейсы

Зимцов Роман, ИВТ 41-23. Лабораторные работы 1–8 по кроссплатформенной разработке. Данные и тарифы вымышлены. В методичке разрешён свободный выбор предметной области.

## Быстрый запуск

Проект создан с Flutter 3.50.3 и Dart 3.14.3. Откройте корневую папку в VS Code и установите рекомендованные расширения Dart и Flutter. Выполните в терминале

```sh
flutter pub get
flutter run -d edge
```

Создайте тестовый аккаунт, например demo@example.test, с вымышленным паролем от шести символов. Без параметров Firebase учётные записи и избранное существуют только до перезагрузки приложения. Для полностью автономного каталога добавьте `--dart-define=OFFLINE=true`. На Android выберите устройство через `flutter devices`, затем выполните `flutter run -d ID`. Для сборки APK требуется Android SDK.

### Локальный HTTP-сервер

На Windows запустите `demo.cmd` при установленном Flutter. Он собирает приложение и запускает сервер на 127.0.0.1. Если вы скачали исходники с GitHub, сначала полностью распакуйте ZIP. Готовая сборка появится в `build/web`. При первой сборке нужен интернет для загрузки зависимостей Flutter. Окно консоли оставьте открытым. Остановка сервера выполняется сочетанием Ctrl+C.

В браузере откройте http://127.0.0.1:8787/ и зарегистрируйтесь. В консоли сервера будут видны GET /api/trips.json и GET /api/trips/2.json после нажатия «Казань → Самара». Оба ответа — JSON. Этот сервер раздаёт фиксированные учебные данные. Для другого источника передайте `--dart-define=API_URL=https://example.org/api/` с завершающей косой чертой. По умолчанию источник расположен в web/api текущего репозитория.

### Демонстрация за две минуты

1. Создайте тестовый аккаунт и введите в поиск «ягоды». Останется рейс Самара → Ульяновск. Очистите строку.
2. Откройте Казань → Самара. Объясните, почему в журнале появился ещё один запрос с ID 2. Сравните ставку 32 500 ₽ с данными списка.
3. Нажмите «В избранное», вернитесь к списку и откройте закладки. Убедитесь, что там один рейс.
4. Выйдите, зарегистрируйте второй аккаунт и проверьте, что его список пуст. Снова войдите в первый аккаунт без обновления страницы и удалите рейс из избранного.
5. Если преподаватель просит показать конкретную работу, откройте её номер в таблице и выберите **Code → Download ZIP**. В папке распакованного этапа выполните `flutter pub get`, затем `flutter run -d edge`.

## Этапы

| Работа | Что проверить | Код |
|---|---|---|
| [№1](https://github.com/SerRomanian/freight-flutter-labs/tree/845937e42125245a45719af5643f464c9d73d955) | Создание проекта, Hello World! | lib/main.dart |
| [№2](https://github.com/SerRomanian/freight-flutter-labs/tree/832112a6775c3a40cf14f4c33b4ddb4a8be8027f) | Список и поиск по городам и грузу | lib/app/features/catalog.dart |
| [№3](https://github.com/SerRomanian/freight-flutter-labs/tree/eebc9970e06e5315442b45e892bcbc6de72da7cf) | Экран с деталями и возврат | lib/app/features/detail.dart |
| [№4](https://github.com/SerRomanian/freight-flutter-labs/tree/bddd22e22c98b72e271f1f9759828c505f78c1a3) | Загрузка списка, обработка ошибки и повтор | lib/data/repository.dart, HomeBloc |
| [№5](https://github.com/SerRomanian/freight-flutter-labs/tree/31f9eb433d9093ce75d4cc06ad2989c2cfceb2b7) | Отдельный запрос по ID | DetailBloc, lib/app/router/router.dart |
| [№6](https://github.com/SerRomanian/freight-flutter-labs/tree/4f65143ef75ba77ca3d5a17596f37ae86379c2ee) | Параметры Firebase, правила доступа | lib/data/firebase_setup.dart, firestore.rules |
| [№7](https://github.com/SerRomanian/freight-flutter-labs/tree/6b4de357a0eeeaba283d1f66e04764b2c2215c0d) | Регистрация, вход и выход | lib/app/features/auth_bloc.dart, lib/data/accounts.dart |
| [№8](https://github.com/SerRomanian/freight-flutter-labs/tree/02f0606dc57d5b6df4d493e5fc94e7c28f5a7ff7) | Запись, чтение и удаление закладок | lib/app/features/favorites.dart, lib/data/favorites.dart |

## Настройка Firebase

1. В [консоли Firebase](https://console.firebase.google.com/) создайте отдельный проект без подключения платёжного аккаунта. Добавьте веб-приложение. Для Android дополнительно зарегистрируйте пакет `ru.ivt4123.freight`.
2. В Authentication включите Email/Password. В Firestore Database создайте базу (default), выберите регион и опубликуйте содержимое firestore.rules на вкладке Rules. Правила ограничивают каждый путь владельцем UID. Отдельных индексов не требуется.
3. Скопируйте firebase.example.json в firebase.local.json и заполните apiKey, appId, messagingSenderId и projectId из настроек веб-приложения. Для Android добавьте androidAppId и androidApiKey из параметров Android-приложения. Не помещайте в файл пароль пользователя или ключ сервисного аккаунта.
4. Выполните `flutter run -d edge --dart-define-from-file=firebase.local.json`. Образец с пустыми строками оставит деморежим. При подключённом облаке подпись «Деморежим» исчезнет.
5. Зарегистрируйтесь. Проверьте нового пользователя в Authentication. Откройте второй рейс и нажмите «В избранное». В Firestore должен появиться документ `users/{uid}/favorites/2` с числом id = 2. Проверьте запись после перезапуска, войдите под другим пользователем, затем вернитесь к первому и удалите запись.

Для локальных эмуляторов Firebase нужны Firebase CLI и Java. В одном терминале выполните `firebase emulators:start --only auth,firestore --project demo-freight`, в другом — `flutter run -d edge --dart-define=EMULATOR=true --dart-define=OFFLINE=true`. Порты Auth и Firestore заданы в firebase.json. Эмулятор Android обращается к 10.0.2.2.

## Проверки

```sh
dart analyze
flutter test
dart run build_runner build
```

Последняя команда обновляет сериализацию при изменении модели. Файл trip.g.dart уже включён в проект. Тесты подставляют ответы из web/api через перехватчик Dio и используют хранилище в памяти. Проверка реальных облачных записей выполняется отдельно.
