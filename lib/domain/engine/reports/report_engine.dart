import '../../models/txn.dart';
import '../../models/txn_type.dart';

/// One row of the day book: every posting transaction of a day/range.
class DayBookRow {
  const DayBookRow({
    required this.txn,
    required this.moneyInPaise,
    required this.moneyOutPaise,
  });

  final Txn txn;
  final int moneyInPaise;
  final int moneyOutPaise;
}

/// Profit & Loss over a range (paise).
class PnlResult {
  const PnlResult({
    required this.salePaise,
    required this.saleReturnsPaise,
    required this.purchasePaise,
    required this.purchaseReturnsPaise,
    required this.expensePaise,
    required this.grossProfitPaise,
    required this.netProfitPaise,
  });

  final int salePaise;
  final int saleReturnsPaise;
  final int purchasePaise;
  final int purchaseReturnsPaise;
  final int expensePaise;
  final int grossProfitPaise;
  final int netProfitPaise;
}

/// Party statement line with running balance.
class StatementRow {
  const StatementRow({
    required this.txn,
    required this.debitPaise, // increases what party owes
    required this.creditPaise, // decreases what party owes
    required this.runningBalancePaise,
  });

  final Txn txn;
  final int debitPaise;
  final int creditPaise;
  final int runningBalancePaise;
}

/// Pure aggregation over already-loaded transactions (which come from the
/// Firestore local cache). No I/O here.
class ReportEngine {
  ReportEngine._();

  // ---------------------------------------------------------------- day book
  static List<DayBookRow> dayBook(List<Txn> txns) {
    final rows = <DayBookRow>[];
    for (final t in txns.where((t) => !t.isDeleted)) {
      final (inP, outP) = switch (t.type) {
        TxnType.sale => (t.receivedNowPaise, 0),
        TxnType.paymentIn => (t.grandTotalPaise, 0),
        TxnType.purchase => (0, t.receivedNowPaise),
        TxnType.paymentOut => (0, t.grandTotalPaise),
        TxnType.expense => (0, t.grandTotalPaise),
        _ => (0, 0),
      };
      rows.add(DayBookRow(txn: t, moneyInPaise: inP, moneyOutPaise: outP));
    }
    rows.sort((a, b) => a.txn.date.compareTo(b.txn.date));
    return rows;
  }

  // -------------------------------------------------------------------- P&L
  /// [cogsPaise] comes from the stock ledger (weighted-average purchase
  /// rates); pass 0 to get a cash-basis view.
  static PnlResult pnl(List<Txn> txns, {int? cogsPaise}) {
    var sale = 0, saleRet = 0, purchase = 0, purchaseRet = 0, expense = 0;
    for (final t in txns.where((t) => !t.isDeleted)) {
      switch (t.type) {
        case TxnType.sale:
          sale += t.taxableTotalPaise;
        case TxnType.creditNote:
          saleRet += t.taxableTotalPaise;
        case TxnType.purchase:
          purchase += t.taxableTotalPaise;
        case TxnType.debitNote:
          purchaseRet += t.taxableTotalPaise;
        case TxnType.expense:
          expense += t.grandTotalPaise;
        default:
          break;
      }
    }
    final netSales = sale - saleRet;
    final cogs = cogsPaise ?? (purchase - purchaseRet);
    final gross = netSales - cogs;
    return PnlResult(
      salePaise: sale,
      saleReturnsPaise: saleRet,
      purchasePaise: purchase,
      purchaseReturnsPaise: purchaseRet,
      expensePaise: expense,
      grossProfitPaise: gross,
      netProfitPaise: gross - expense,
    );
  }

  // -------------------------------------------------------- party statement
  /// Chronological ledger of one party. Positive running balance =
  /// party owes the firm.
  static List<StatementRow> partyStatement({
    required List<Txn> partyTxns,
    required int openingBalancePaise,
  }) {
    final sorted = partyTxns.where((t) => !t.isDeleted).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    var running = openingBalancePaise;
    final rows = <StatementRow>[];
    for (final t in sorted) {
      final config = txnTypeConfigs[t.type]!;
      var effect = t.grandTotalPaise * config.partyBalanceEffect;
      if (config.settleable && t.receivedNowPaise > 0) {
        effect -= t.receivedNowPaise * config.partyBalanceEffect;
      }
      // Bounced cheques contribute nothing.
      if (t.mode == PaymentMode.cheque &&
          t.chequeStatus == ChequeStatus.bounced) {
        effect = 0;
      }
      if (effect == 0 && config.partyBalanceEffect == 0) continue;
      running += effect;
      rows.add(StatementRow(
        txn: t,
        debitPaise: effect > 0 ? effect : 0,
        creditPaise: effect < 0 ? -effect : 0,
        runningBalancePaise: running,
      ));
    }
    return rows;
  }

  // ------------------------------------------------------------- cash flow
  /// Net money movement per account from a list of txns.
  static Map<String, int> accountFlows(List<Txn> txns) {
    final flows = <String, int>{};
    void add(String accountId, int delta) {
      if (accountId.isEmpty || delta == 0) return;
      flows[accountId] = (flows[accountId] ?? 0) + delta;
    }

    for (final t in txns.where((t) => !t.isDeleted)) {
      final chequePending = t.mode == PaymentMode.cheque &&
          t.chequeStatus != ChequeStatus.deposited;
      switch (t.type) {
        case TxnType.paymentIn:
          if (!chequePending) add(t.accountId, t.grandTotalPaise);
        case TxnType.paymentOut:
          if (!chequePending) add(t.accountId, -t.grandTotalPaise);
        case TxnType.expense:
          add(t.accountId, -t.grandTotalPaise);
        case TxnType.transfer:
          add(t.fromAccountId, -t.grandTotalPaise);
          add(t.toAccountId, t.grandTotalPaise);
        case TxnType.sale:
        case TxnType.debitNote:
          add(t.accountId, t.receivedNowPaise);
        case TxnType.purchase:
        case TxnType.creditNote:
          add(t.accountId, -t.receivedNowPaise);
        default:
          break;
      }
    }
    return flows;
  }

  // ------------------------------------------------------- sales registers
  /// Total, tax and count per rate — feeds the sale/purchase register
  /// summary footer.
  static ({int taxable, int tax, int total, int count}) registerTotals(
      List<Txn> txns, TxnType type) {
    var taxable = 0, tax = 0, total = 0, count = 0;
    for (final t in txns.where((t) => !t.isDeleted && t.type == type)) {
      taxable += t.taxableTotalPaise;
      tax += t.taxTotalPaise;
      total += t.grandTotalPaise;
      count += 1;
    }
    return (taxable: taxable, tax: tax, total: total, count: count);
  }
}
