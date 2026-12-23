import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../di/di.dart';

const projectId = String.fromEnvironment('projectId');
const emulator = bool.fromEnvironment('EMULATOR');
const useFirebase = projectId != '' || emulator;
Future<void> initFirebase() async {
  if (!useFirebase) return;
  const app = String.fromEnvironment('appId');
  const androidApp = String.fromEnvironment('androidAppId');
  const key = String.fromEnvironment('apiKey');
  const androidKey = String.fromEnvironment('androidApiKey');
  const sender = String.fromEnvironment('messagingSenderId');
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final appId = android ? androidApp : app;
  if (!emulator && (appId.isEmpty || sender.isEmpty || key.isEmpty)) {
    throw StateError(
      'Проверьте конфигурацию Firebase для выбранной платформы.',
    );
  }
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: emulator
          ? 'demo-api-key'
          : (android && androidKey.isNotEmpty ? androidKey : key),
      appId: emulator
          ? '1:123456789:${android ? "android" : "web"}:0123456789abcdef'
          : appId,
      messagingSenderId: emulator ? '123456789' : sender,
      projectId: emulator ? 'demo-freight' : projectId,
      authDomain: emulator
          ? 'demo-freight.firebaseapp.com'
          : '$projectId.firebaseapp.com',
    ),
  );
  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;
  if (emulator) {
    final host = android ? '10.0.2.2' : '127.0.0.1';
    await auth.useAuthEmulator(host, 9099);
    db.useFirestoreEmulator(host, 8080);
  }
  getIt.registerSingleton<FirebaseAuth>(auth);
  getIt.registerSingleton<FirebaseFirestore>(db);
}
