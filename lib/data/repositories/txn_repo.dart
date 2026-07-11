import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/txn.dart';
import '../../domain/models/txn_type.dart';
import '../firestore_paths.dart';
import '../firestore_retry.dart';

/// Read-side queries for transactions. All writes go through TxnWriter.
class TxnRepo {
  TxnRepo(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String firmId) =>
      _db.collection(FsPaths.txns(firmId));

  Stream<List<Txn>> watchByType(String firmId, TxnType type) =>
      withPermissionRetry(() => _col(firmId)
          .where('type', isEqualTo: type.id)
          .where('isDeleted', isEqualTo: false)
          .snapshots()
          .map(_toSortedList));

  Stream<List<Txn>> watchByParty(String firmId, String partyId) =>
      withPermissionRetry(() => _col(firmId)
          .where('partyId', isEqualTo: partyId)
          .where('isDeleted', isEqualTo: false)
          .snapshots()
          .map(_toSortedList));

  /// All transactions within [from, to] (inclusive), any type — feeds the
  /// report engine from the local cache.
  Stream<List<Txn>> watchRange(String firmId, DateTime from, DateTime to) =>
      withPermissionRetry(() => _col(firmId)
          .where('date',
              isGreaterThanOrEqualTo: from.millisecondsSinceEpoch)
          .where('date', isLessThanOrEqualTo: to.millisecondsSinceEpoch)
          .snapshots()
          .map((snap) => _toSortedList(snap)
              .where((t) => !t.isDeleted)
              .toList()));

  Future<Txn?> get(String firmId, String id) async {
    final snap = await _db.doc(FsPaths.txn(firmId, id)).get();
    if (!snap.exists) return null;
    return Txn.fromMap(snap.id, snap.data()!);
  }

  /// Open (not fully settled) sale/purchase documents of a party, for the
  /// payment allocation screen.
  Future<List<Txn>> openInvoicesOf(
    String firmId,
    String partyId, {
    required bool receivable, // true → sales, false → purchases
  }) async {
    final type = receivable ? TxnType.sale : TxnType.purchase;
    final snap = await _col(firmId)
        .where('partyId', isEqualTo: partyId)
        .where('type', isEqualTo: type.id)
        .where('isDeleted', isEqualTo: false)
        .get();
    final txns = snap.docs
        .map((d) => Txn.fromMap(d.id, d.data()))
        .where((t) => t.balancePaise > 0)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return txns;
  }

  /// Detects duplicate numbers for a type+fy (post-sync reconciliation).
  Future<bool> numberExists(
    String firmId,
    TxnType type,
    String fy,
    String number, {
    String? excludingId,
  }) async {
    final snap = await _col(firmId)
        .where('type', isEqualTo: type.id)
        .where('fy', isEqualTo: fy)
        .where('number', isEqualTo: number)
        .where('isDeleted', isEqualTo: false)
        .get();
    return snap.docs.any((d) => d.id != excludingId);
  }

  /// Next document number for a type+fy from the counter document.
  Future<int> nextNumber(String firmId, TxnType type, String fy) async {
    final snap =
        await _db.doc(FsPaths.counter(firmId, '${type.id}_$fy')).get();
    if (!snap.exists) return 1;
    return ((snap.data()!)['next'] as num?)
            ?.toInt() ??
        1;
  }

  static List<Txn> _toSortedList(
          QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => Txn.fromMap(d.id, d.data())).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
}
