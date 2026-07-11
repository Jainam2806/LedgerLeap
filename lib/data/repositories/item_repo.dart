import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/item.dart';
import '../firestore_paths.dart';
import '../firestore_retry.dart';

class ItemRepo {
  ItemRepo(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String firmId) =>
      _db.collection(FsPaths.items(firmId));

  Stream<List<Item>> watchAll(String firmId) => withPermissionRetry(() => _col(firmId)
      .where('isDeleted', isEqualTo: false)
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => Item.fromMap(d.id, d.data()))
          .toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()))));

  Future<Item?> get(String firmId, String id) async {
    final snap = await _db.doc(FsPaths.item(firmId, id)).get();
    if (!snap.exists) return null;
    return Item.fromMap(snap.id, snap.data()!);
  }

  /// Finds an item by exact barcode/SKU (for scanner flows).
  Future<Item?> findByCode(String firmId, String code) async {
    final snap = await _col(firmId)
        .where('code', isEqualTo: code)
        .where('isDeleted', isEqualTo: false)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    final d = snap.docs.single;
    return Item.fromMap(d.id, d.data());
  }

  Future<String> create(String firmId, Item item) async {
    final ref = _col(firmId).doc();
    await ref.set({
      ...item.toMap(),
      'stockQty': item.openingStock, // opening stock seeds running qty
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  /// Master-data update; stockQty belongs to TxnWriter except for
  /// opening-stock corrections.
  Future<void> update(String firmId, Item oldItem, Item item) async {
    final map = item.toMap()..remove('stockQty');
    final openingDelta = item.openingStock - oldItem.openingStock;
    await _db.doc(FsPaths.item(firmId, item.id)).update({
      ...map,
      if (openingDelta != 0) 'stockQty': FieldValue.increment(openingDelta),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> softDelete(String firmId, String id) =>
      _db.doc(FsPaths.item(firmId, id)).update({
        'isDeleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });
}
