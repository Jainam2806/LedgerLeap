import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/account.dart';
import '../firestore_paths.dart';
import '../firestore_retry.dart';

class AccountRepo {
  AccountRepo(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String firmId) =>
      _db.collection(FsPaths.accounts(firmId));

  Stream<List<Account>> watchAll(String firmId) => withPermissionRetry(() => _col(firmId)
      .where('isDeleted', isEqualTo: false)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => Account.fromMap(d.id, d.data()))
          .toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()))));

  Future<Account?> get(String firmId, String id) async {
    final snap = await _db.doc(FsPaths.account(firmId, id)).get();
    if (!snap.exists) return null;
    return Account.fromMap(snap.id, snap.data()!);
  }

  Future<String> create(String firmId, Account account) async {
    final ref = _col(firmId).doc();
    await ref.set({
      ...account.toMap(),
      'currentBalance': account.openingBalancePaise,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> update(
      String firmId, Account oldAccount, Account account) async {
    final map = account.toMap()..remove('currentBalance');
    final openingDelta =
        account.openingBalancePaise - oldAccount.openingBalancePaise;
    await _db.doc(FsPaths.account(firmId, account.id)).update({
      ...map,
      if (openingDelta != 0)
        'currentBalance': FieldValue.increment(openingDelta),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> softDelete(String firmId, String id) =>
      _db.doc(FsPaths.account(firmId, id)).update({
        'isDeleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
}
