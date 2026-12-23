import 'package:material_ui/material_ui.dart';

import 'app/router/router.dart';
import 'di/di.dart';
import 'data/repository.dart';
import 'data/firebase_setup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setup(offline: const bool.fromEnvironment('OFFLINE'));
  try {
    await initFirebase();
    runApp(MainApp(getIt<TripsRepository>()));
  } catch (e) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Не удалось подключить Firebase. Проверьте конфигурацию и сеть.',
            ),
          ),
        ),
      ),
    );
  }
}
