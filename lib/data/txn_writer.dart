import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../domain/engine/ledger/txn_effects.dart';
import '../domain/models/txn.dart';
import '../domain/models/txn_type.dart';
import 'firestore_paths.dart';

/// The single choke point through which every transaction mutation flows.
///
/// Each public method builds ONE atomic [WriteBatch] containing:
///  - the txn document itself
///  - stockMoves rows (created for the new state, deleted for the old)
///  - denormalized balance increments (party, item stock, accounts)
///  - settlement increments + status recompute on allocated invoices
///  - monthly stats rollup increments
///
/// Nothing else in the app may write these fields directly.
class TxnWriter {
  TxnWriter(this._db);

  final FirebaseFirestore _db;

  static String monthKey(DateTime date) => DateFormat('yyyyMM').format(date);

  /// Create a transaction and apply its effects.
  Future<void> create({required String firmId, required Txn txn}) async {
    final batch = _db.batch();
    final effects = effectsOf(txn);

    batch.set(_db.doc(FsPaths.txn(firmId, txn.id)), {
      ...txn.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _applyEffects(
      batch: batch,
      firmId: firmId,
      txn: txn,
      effects: effects,
      deleteOldMovesForTxnId: null,
    );
    await batch.commit();
  }

  /// Replace a transaction with a new version, reversing old effects and
  /// applying new ones in the same batch.
  Future<void> update({
    required String firmId,
    required Txn oldTxn,
    required Txn newTxn,
  }) async {
    assert(oldTxn.id == newTxn.id);
    final batch = _db.batch();
    final delta = effectsOf(oldTxn).inverted().merged(effectsOf(newTxn));

    batch.set(
      _db.doc(FsPaths.txn(firmId, newTxn.id)),
      {
        ...newTxn.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: false),
    );

    await _applyEffects(
      batch: batch,
      firmId: firmId,
      txn: newTxn,
      effects: delta,
      deleteOldMovesForTxnId: oldTxn.id,
    );
    await batch.commit();
  }

  /// Soft-delete a transaction and reverse its effects.
  Future<void> delete({required String firmId, required Txn txn}) async {
    final batch = _db.batch();
    final effects = effectsOf(txn).inverted();

    batch.update(_db.doc(FsPaths.txn(firmId, txn.id)), {
      'isDeleted': true,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await _applyEffects(
      batch: batch,
      firmId: firmId,
      txn: txn,
      effects: effects,
      deleteOldMovesForTxnId: txn.id,
      createMoves: false,
    );
    await batch.commit();
  }

  Future<void> _applyEffects({
    required WriteBatch batch,
    required String firmId,
    required Txn txn,
    required TxnEffects effects,
    required String? deleteOldMovesForTxnId,
    bool createMoves = true,
  }) async {
    // Party balance + loyalty.
    final partyIds = {
      ...effects.partyBalanceDeltas.keys,
      ...effects.partyLoyaltyDeltas.keys,
    };
    for (final partyId in partyIds) {
      final updates = <String, dynamic>{};
      final bal = effects.partyBalanceDeltas[partyId];
      if (bal != null && bal != 0) {
        updates['currentBalance'] = FieldValue.increment(bal);
      }
      final loyalty = effects.partyLoyaltyDeltas[partyId];
      if (loyalty != null && loyalty != 0) {
        updates['loyaltyPoints'] = FieldValue.increment(loyalty);
      }
      if (updates.isNotEmpty) {
        batch.update(_db.doc(FsPaths.party(firmId, partyId)), updates);
      }
    }

    // Item stock.
    effects.stockDeltas.forEach((itemId, delta) {
      if (delta != 0) {
        batch.update(_db.doc(FsPaths.item(firmId, itemId)), {
          'stockQty': FieldValue.increment(delta),
        });
      }
    });

    // Accounts.
    effects.accountDeltas.forEach((accountId, delta) {
      if (delta != 0) {
        batch.update(_db.doc(FsPaths.account(firmId, accountId)), {
          'currentBalance': FieldValue.increment(delta),
        });
      }
    });

    // Settlement on allocated documents, with status recompute.
    for (final entry in effects.settleDeltas.entries) {
      if (entry.value == 0) continue;
      final targetRef = _db.doc(FsPaths.txn(firmId, entry.key));
      final snap = await targetRef.get();
      if (!snap.exists) continue;
      final data = snap.data()! as Map<String, dynamic>;
      final grandTotal = (data['grandTotal'] as num?)?.toInt() ?? 0;
      final settled =
          ((data['amountSettled'] as num?)?.toInt() ?? 0) + entry.value;
      final status = settled <= 0 && grandTotal > 0
          ? 'unpaid'
          : settled >= grandTotal
              ? 'paid'
              : 'partial';
      batch.update(targetRef, {
        'amountSettled': FieldValue.increment(entry.value),
        'status': status,
      });
    }

    // Stock moves: drop the txn's old rows, then write the new state's rows.
    if (deleteOldMovesForTxnId != null) {
      final old = await _db
          .collection(FsPaths.stockMoves(firmId))
          .where('txnId', isEqualTo: deleteOldMovesForTxnId)
          .get();
      for (final doc in old.docs) {
        batch.delete(doc.reference);
      }
    }
    if (createMoves) {
      for (final move in effects.stockMoves) {
        final ref = _db.collection(FsPaths.stockMoves(firmId)).doc();
        batch.set(ref, {
          'txnId': txn.id,
          'txnType': txn.type.id,
          'txnNumber': txn.number,
          'date': txn.date.millisecondsSinceEpoch,
          'itemId': move.itemId,
          'itemName': move.itemName,
          'qtyDelta': move.qtyDelta,
          'ratePerBaseUnit': move.ratePerBaseUnitPaise,
          'batchNo': move.batchNo,
        });
      }
    }

    // Monthly stats rollup.
    if (effects.statsDeltas.isNotEmpty) {
      final statsRef =
          _db.doc(FsPaths.statsMonth(firmId, monthKey(txn.date)));
      batch.set(
        statsRef,
        effects.statsDeltas
            .map((field, delta) => MapEntry(field, FieldValue.increment(delta))),
        SetOptions(merge: true),
      );
    }

    // Counter bump for brand-new numbered documents.
    if (deleteOldMovesForTxnId == null && txn.number.isNotEmpty) {
      final numeric = int.tryParse(
          RegExp(r'(\d+)\s*$').firstMatch(txn.number)?.group(1) ?? '');
      if (numeric != null && txn.fy.isNotEmpty) {
        final counterRef = _db.doc(
            FsPaths.counter(firmId, '${txn.type.id}_${txn.fy}'));
        final snap = await counterRef.get();
        final current = snap.exists
            ? ((snap.data()! as Map<String, dynamic>)['next'] as num?)
                    ?.toInt() ??
                1
            : 1;
        if (numeric >= current) {
          batch.set(counterRef, {'next': numeric + 1}, SetOptions(merge: true));
        }
      }
    }
  }
}
