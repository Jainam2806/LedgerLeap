/// An invoice (or note) that still has an open balance to settle.
class OpenInvoice {
  const OpenInvoice({
    required this.txnId,
    required this.txnNumber,
    required this.date,
    required this.balancePaise,
  }) : assert(balancePaise >= 0);

  final String txnId;
  final String txnNumber;
  final DateTime date;
  final int balancePaise;
}

/// One payment → invoice allocation row.
class Allocation {
  const Allocation({
    required this.txnId,
    required this.txnNumber,
    required this.amountPaise,
  });

  final String txnId;
  final String txnNumber;
  final int amountPaise;

  Map<String, dynamic> toMap() => {
        'txnId': txnId,
        'txnNumber': txnNumber,
        'amount': amountPaise,
      };
}

class AllocationResult {
  const AllocationResult({required this.allocations, required this.unappliedPaise});

  final List<Allocation> allocations;

  /// Payment amount left over after all open invoices are settled
  /// (stays on the party as an advance / on-account credit).
  final int unappliedPaise;
}

/// Pure allocation math. No Firestore.
class AllocationEngine {
  AllocationEngine._();

  /// Spread [amountPaise] over [openInvoices] oldest-first (FIFO).
  static AllocationResult fifo({
    required int amountPaise,
    required List<OpenInvoice> openInvoices,
  }) {
    assert(amountPaise >= 0);
    final sorted = [...openInvoices]
      ..sort((a, b) => a.date.compareTo(b.date));

    var remaining = amountPaise;
    final allocations = <Allocation>[];
    for (final inv in sorted) {
      if (remaining <= 0) break;
      if (inv.balancePaise <= 0) continue;
      final applied =
          remaining >= inv.balancePaise ? inv.balancePaise : remaining;
      allocations.add(Allocation(
        txnId: inv.txnId,
        txnNumber: inv.txnNumber,
        amountPaise: applied,
      ));
      remaining -= applied;
    }
    return AllocationResult(allocations: allocations, unappliedPaise: remaining);
  }

  /// Validate a manual allocation set against open balances.
  /// Returns null when valid, else an error message.
  static String? validateManual({
    required int amountPaise,
    required List<OpenInvoice> openInvoices,
    required List<Allocation> allocations,
  }) {
    final byId = {for (final i in openInvoices) i.txnId: i};
    var total = 0;
    for (final a in allocations) {
      final inv = byId[a.txnId];
      if (inv == null) return 'Unknown invoice ${a.txnNumber}';
      if (a.amountPaise < 0) return 'Negative allocation to ${a.txnNumber}';
      if (a.amountPaise > inv.balancePaise) {
        return 'Allocation to ${a.txnNumber} exceeds its balance';
      }
      total += a.amountPaise;
    }
    if (total > amountPaise) {
      return 'Allocations exceed the payment amount';
    }
    return null;
  }
}

/// Status of a settle-able document given its total and settled amounts.
enum SettlementStatus { unpaid, partial, paid }

SettlementStatus settlementStatusOf({
  required int grandTotalPaise,
  required int amountSettledPaise,
}) {
  if (amountSettledPaise <= 0 && grandTotalPaise > 0) {
    return SettlementStatus.unpaid;
  }
  if (amountSettledPaise >= grandTotalPaise) return SettlementStatus.paid;
  return SettlementStatus.partial;
}
