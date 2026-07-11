import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/party.dart';
import '../firestore_paths.dart';
import '../firestore_retry.dart';

class PartyRepo {
  PartyRepo(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String firmId) =>
      _db.collection(FsPaths.parties(firmId));

  Stream<List<Party>> watchAll(String firmId) => withPermissionRetry(() => _col(firmId)
      .where('isDeleted', isEqualTo: false)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => Party.fromMap(d.id, d.data()))
          .toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()))));

  Future<Party?> get(String firmId, String id) async {
    final snap = await _db.doc(FsPaths.party(firmId, id)).get();
    if (!snap.exists) return null;
    return Party.fromMap(snap.id, snap.data()!);
  }

  Future<String> create(String firmId, Party party) async {
    final ref = _col(firmId).doc();
    await ref.set({
      ...party.toMap(),
      // Opening balance seeds the running balance.
      'currentBalance': party.signedOpeningBalancePaise,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// Master-data update. Never touches currentBalance/loyaltyPoints —
  /// those belong to TxnWriter — except to re-seed when the opening
  /// balance itself changes.
  Future<void> update(String firmId, Party oldParty, Party party) async {
    final map = party.toMap()
      ..remove('currentBalance')
      ..remove('loyaltyPoints');
    final openingDelta =
        party.signedOpeningBalancePaise - oldParty.signedOpeningBalancePaise;
    await _db.doc(FsPaths.party(firmId, party.id)).update({
      ...map,
      if (openingDelta != 0)
        'currentBalance': FieldValue.increment(openingDelta),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> softDelete(String firmId, String id) =>
      _db.doc(FsPaths.party(firmId, id)).update({
        'isDeleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
}
