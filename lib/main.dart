import 'package:cloud_firestore/cloud_firestore.dart';

import 'data/favorites.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'data/accounts.dart';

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
    final accounts = useFirebase
        ? FirebaseAccounts(getIt<FirebaseAuth>())
        : DemoAccounts();
    runApp(
      MainApp(
        getIt<TripsRepository>(),
        accounts,
        useFirebase
            ? CloudFavorites(getIt<FirebaseFirestore>())
            : DemoFavorites(),
      ),
    );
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
