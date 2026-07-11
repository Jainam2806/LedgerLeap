import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/recurring.dart';
import '../firestore_paths.dart';
import '../firestore_retry.dart';

class RecurringRepo {
  RecurringRepo(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String firmId) =>
      _db.collection(FsPaths.recurring(firmId));

  Stream<List<RecurringInvoice>> watchAll(String firmId) =>
      withPermissionRetry(() => _col(firmId).snapshots().map((snap) => snap.docs
          .map((d) => RecurringInvoice.fromMap(d.id, d.data()))
          .toList()
        ..sort((a, b) => a.nextRunDate.compareTo(b.nextRunDate))));

  Future<List<RecurringInvoice>> due(String firmId, DateTime asOf) async {
    final snap = await _col(firmId)
        .where('active', isEqualTo: true)
        .where('nextRunDate', isLessThanOrEqualTo: asOf.millisecondsSinceEpoch)
        .get();
    return snap.docs.map((d) => RecurringInvoice.fromMap(d.id, d.data())).toList();
  }

  Future<void> create(String firmId, RecurringInvoice recurring) =>
      _col(firmId).doc().set(recurring.toMap());

  Future<void> update(String firmId, RecurringInvoice recurring) =>
      _db.doc('${FsPaths.recurring(firmId)}/${recurring.id}').update(recurring.toMap());

  Future<void> setActive(String firmId, String id, bool active) =>
      _db.doc('${FsPaths.recurring(firmId)}/$id').update({'active': active});

  Future<void> delete(String firmId, String id) =>
      _db.doc('${FsPaths.recurring(firmId)}/$id').delete();
}
