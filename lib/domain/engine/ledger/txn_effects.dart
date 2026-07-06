import '../../models/txn.dart';
import '../../models/txn_type.dart';

/// A stock-ledger entry to be written alongside a transaction.
class StockMoveRecord {
  const StockMoveRecord({
    required this.itemId,
    required this.itemName,
    required this.qtyDelta,
    required this.ratePerBaseUnitPaise,
    required this.batchNo,
  });

  final String itemId;
  final String itemName;
  final num qtyDelta; // in base units, signed
  final int ratePerBaseUnitPaise;
  final String batchNo;
}

/// The complete side-effect set of one transaction on denormalized state.
/// All maps are keyed by document id; values are signed deltas.
class TxnEffects {
  TxnEffects({
    Map<String, int>? partyBalanceDeltas,
    Map<String, num>? partyLoyaltyDeltas,
    Map<String, num>? stockDeltas,
    Map<String, int>? accountDeltas,
    Map<String, int>? settleDeltas,
    Map<String, int>? statsDeltas,
    List<StockMoveRecord>? stockMoves,
  })  : partyBalanceDeltas = partyBalanceDeltas ?? {},
        partyLoyaltyDeltas = partyLoyaltyDeltas ?? {},
        stockDeltas = stockDeltas ?? {},
        accountDeltas = accountDeltas ?? {},
        settleDeltas = settleDeltas ?? {},
        statsDeltas = statsDeltas ?? {},
        stockMoves = stockMoves ?? [];

  final Map<String, int> partyBalanceDeltas;
  final Map<String, num> partyLoyaltyDeltas;
  final Map<String, num> stockDeltas;
  final Map<String, int> accountDeltas;

  /// txnId → delta to that document's amountSettled.
  final Map<String, int> settleDeltas;

  /// stats field name → paise delta for the txn's month bucket.
  final Map<String, int> statsDeltas;

  final List<StockMoveRecord> stockMoves;

  /// Effects that exactly cancel these (for delete / the "old" side of edit).
  TxnEffects inverted() => TxnEffects(
        partyBalanceDeltas:
            partyBalanceDeltas.map((k, v) => MapEntry(k, -v)),
        partyLoyaltyDeltas:
            partyLoyaltyDeltas.map((k, v) => MapEntry(k, -v)),
        stockDeltas: stockDeltas.map((k, v) => MapEntry(k, -v)),
        accountDeltas: accountDeltas.map((k, v) => MapEntry(k, -v)),
        settleDeltas: settleDeltas.map((k, v) => MapEntry(k, -v)),
        statsDeltas: statsDeltas.map((k, v) => MapEntry(k, -v)),
        stockMoves: const [], // reversal deletes old moves instead
      );

  /// Merge another effect set into this one (for edits: old.inverted() + new).
  TxnEffects merged(TxnEffects other) {
    Map<K, V> mergeNum<K, V extends num>(Map<K, V> a, Map<K, V> b) {
      final out = Map<K, V>.from(a);
      b.forEach((k, v) {
        final existing = out[k];
        out[k] = ((existing ?? 0) + v) as V;
      });
      return out;
    }

    return TxnEffects(
      partyBalanceDeltas:
          mergeNum(partyBalanceDeltas, other.partyBalanceDeltas),
      partyLoyaltyDeltas:
          mergeNum(partyLoyaltyDeltas, other.partyLoyaltyDeltas),
      stockDeltas: mergeNum(stockDeltas, other.stockDeltas),
      accountDeltas: mergeNum(accountDeltas, other.accountDeltas),
      settleDeltas: mergeNum(settleDeltas, other.settleDeltas),
      statsDeltas: mergeNum(statsDeltas, other.statsDeltas),
      stockMoves: [...stockMoves, ...other.stockMoves],
    );
  }
}

/// Computes the full denormalized side-effect set for a transaction.
/// Pure function — the single source of truth for ledger semantics.
TxnEffects effectsOf(Txn txn) {
  final config = txnTypeConfigs[txn.type]!;
  final effects = TxnEffects();

  if (txn.isDeleted) return effects; // soft-deleted docs contribute nothing

  // A bounced cheque payment is fully void.
  final isVoidCheque = txn.mode == PaymentMode.cheque &&
      txn.chequeStatus == ChequeStatus.bounced;
  if (isVoidCheque) return effects;

  // ---- stock ----
  if (config.stockEffect != 0 && config.hasLines) {
    for (final line in txn.lines) {
      if (line.itemId.isEmpty) continue; // free-text line
      final delta = line.baseQty * config.stockEffect;
      effects.stockDeltas[line.itemId] =
          (effects.stockDeltas[line.itemId] ?? 0) + delta;
      final baseQtyAbs = line.baseQty == 0 ? 1 : line.baseQty;
      effects.stockMoves.add(StockMoveRecord(
        itemId: line.itemId,
        itemName: line.name,
        qtyDelta: delta,
        ratePerBaseUnitPaise:
            (line.taxableValuePaise / baseQtyAbs).round(),
        batchNo: line.batchNo,
      ));
    }
  }

  // ---- party balance ----
  if (config.hasParty && txn.partyId.isNotEmpty) {
    var delta = txn.grandTotalPaise * config.partyBalanceEffect;
    // Cash collected on the spot immediately reduces what the party owes.
    if (config.settleable && txn.receivedNowPaise > 0) {
      delta -= txn.receivedNowPaise * config.partyBalanceEffect;
    }
    if (delta != 0) {
      effects.partyBalanceDeltas[txn.partyId] = delta;
    }
    // Loyalty
    final loyalty = txn.loyaltyPointsEarned - txn.loyaltyPointsRedeemed;
    if (loyalty != 0) {
      effects.partyLoyaltyDeltas[txn.partyId] = loyalty;
    }
  }

  // ---- accounts ----
  // Cheques only hit the bank once deposited.
  final chequePending = txn.mode == PaymentMode.cheque &&
      txn.chequeStatus != ChequeStatus.deposited;
  switch (txn.type) {
    case TxnType.paymentIn:
      if (txn.accountId.isNotEmpty && !chequePending) {
        effects.accountDeltas[txn.accountId] = txn.grandTotalPaise;
      }
    case TxnType.paymentOut:
      if (txn.accountId.isNotEmpty && !chequePending) {
        effects.accountDeltas[txn.accountId] = -txn.grandTotalPaise;
      }
    case TxnType.expense:
      if (txn.accountId.isNotEmpty) {
        effects.accountDeltas[txn.accountId] = -txn.grandTotalPaise;
      }
    case TxnType.transfer:
      if (txn.fromAccountId.isNotEmpty) {
        effects.accountDeltas[txn.fromAccountId] = -txn.grandTotalPaise;
      }
      if (txn.toAccountId.isNotEmpty) {
        effects.accountDeltas[txn.toAccountId] =
            (effects.accountDeltas[txn.toAccountId] ?? 0) +
                txn.grandTotalPaise;
      }
    case TxnType.sale:
    case TxnType.debitNote:
      if (txn.receivedNowPaise > 0 && txn.accountId.isNotEmpty) {
        effects.accountDeltas[txn.accountId] = txn.receivedNowPaise;
      }
    case TxnType.purchase:
    case TxnType.creditNote:
      if (txn.receivedNowPaise > 0 && txn.accountId.isNotEmpty) {
        effects.accountDeltas[txn.accountId] = -txn.receivedNowPaise;
      }
    default:
      break;
  }

  // ---- settlement of other documents (payments allocating to invoices) ----
  if (txn.type == TxnType.paymentIn || txn.type == TxnType.paymentOut) {
    for (final alloc in txn.allocations) {
      effects.settleDeltas[alloc.txnId] =
          (effects.settleDeltas[alloc.txnId] ?? 0) + alloc.amountPaise;
    }
    // Settlement discount also closes that much of the invoice balance.
    if (txn.discountGivenPaise > 0 && txn.allocations.isNotEmpty) {
      final first = txn.allocations.first;
      effects.settleDeltas[first.txnId] =
          (effects.settleDeltas[first.txnId] ?? 0) + txn.discountGivenPaise;
      // And reduces the party's outstanding as well.
      if (txn.partyId.isNotEmpty) {
        final sign = txn.type == TxnType.paymentIn ? -1 : 1;
        effects.partyBalanceDeltas[txn.partyId] =
            (effects.partyBalanceDeltas[txn.partyId] ?? 0) +
                sign * txn.discountGivenPaise;
      }
    }
  }

  // ---- stats ----
  final statsField = switch (txn.type) {
    TxnType.sale => 'saleTotal',
    TxnType.purchase => 'purchaseTotal',
    TxnType.creditNote => 'creditNoteTotal',
    TxnType.debitNote => 'debitNoteTotal',
    TxnType.expense => 'expenseTotal',
    TxnType.paymentIn => 'paymentInTotal',
    TxnType.paymentOut => 'paymentOutTotal',
    _ => null,
  };
  if (statsField != null) {
    effects.statsDeltas[statsField] = txn.grandTotalPaise;
    effects.statsDeltas['txnCount'] = 1;
  }

  return effects;
}
