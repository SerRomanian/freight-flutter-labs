import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract interface class Accounts {
  String? get uid;
  String? get email;
  Future<void> register(String email, String password);
  Future<void> login(String email, String password);
  Future<void> logout();
}

class FirebaseAccounts implements Accounts {
  final FirebaseAuth auth;
  FirebaseAccounts(this.auth);
  @override
  String? get uid => auth.currentUser?.uid;
  @override
  String? get email => auth.currentUser?.email;
  @override
  Future<void> register(String email, String password) async {
    await auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> login(String email, String password) async {
    await auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> logout() => auth.signOut();
}

// Только для демонстрации. Данные не покидают память процесса.
class DemoAccounts implements Accounts {
  final _entries = <String, String>{};
  @override
  String? email;
  @override
  String? get uid => email;
  String _fingerprint(String e, String p) =>
      sha256.convert(utf8.encode('$e\u0000$p')).toString();
  @override
  Future<void> register(String e, String p) async {
    if (_entries.containsKey(e)) {
      throw const FormatException('Почта уже занята');
    }
    _entries[e] = _fingerprint(e, p);
    email = e;
  }

  @override
  Future<void> login(String e, String p) async {
    if (_entries[e] != _fingerprint(e, p)) {
      throw const FormatException('Неверная почта или пароль');
    }
    email = e;
  }

  @override
  Future<void> logout() async {
    email = null;
  }
}
