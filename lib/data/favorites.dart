import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class Favorites {
  Future<Set<int>> list(String uid);
  Future<void> save(String uid, int id);
  Future<void> remove(String uid, int id);
}

class CloudFavorites implements Favorites {
  CloudFavorites(this.db);
  final FirebaseFirestore db;
  CollectionReference<Map<String, dynamic>> _items(String uid) =>
      db.collection('users').doc(uid).collection('favorites');
  @override
  Future<Set<int>> list(String uid) async {
    final snapshot = await _items(uid).get();
    return {for (final doc in snapshot.docs) doc.data()['id'] as int};
  }

  @override
  Future<void> save(String uid, int id) =>
      _items(uid).doc('$id').set({'id': id});
  @override
  Future<void> remove(String uid, int id) => _items(uid).doc('$id').delete();
}

class DemoFavorites implements Favorites {
  final data = <String, Set<int>>{};
  @override
  Future<Set<int>> list(String uid) async => {...?data[uid]};
  @override
  Future<void> save(String uid, int id) async {
    (data[uid] ??= <int>{}).add(id);
  }

  @override
  Future<void> remove(String uid, int id) async {
    data[uid]?.remove(id);
  }
}
