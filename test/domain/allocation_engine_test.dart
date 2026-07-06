import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/domain/engine/ledger/allocation_engine.dart';
import 'package:ledgerleap/domain/engine/numbering/invoice_numbering.dart';

void main() {
  final invoices = [
    OpenInvoice(
      txnId: 'c',
      txnNumber: 'INV-3',
      date: DateTime(2026, 6, 20),
      balancePaise: 30000,
    ),
    OpenInvoice(
      txnId: 'a',
      txnNumber: 'INV-1',
      date: DateTime(2026, 6, 1),
      balancePaise: 50000,
    ),
    OpenInvoice(
      txnId: 'b',
      txnNumber: 'INV-2',
      date: DateTime(2026, 6, 10),
      balancePaise: 20000,
    ),
  ];

  group('AllocationEngine.fifo', () {
    test('allocates oldest first', () {
      final r = AllocationEngine.fifo(
        amountPaise: 60000,
        openInvoices: invoices,
      );
      expect(r.allocations, hasLength(2));
      expect(r.allocations[0].txnId, 'a');
      expect(r.allocations[0].amountPaise, 50000);
      expect(r.allocations[1].txnId, 'b');
      expect(r.allocations[1].amountPaise, 10000);
      expect(r.unappliedPaise, 0);
    });

    test('partial payment settles part of the oldest invoice', () {
      final r = AllocationEngine.fifo(
        amountPaise: 20000,
        openInvoices: invoices,
      );
      expect(r.allocations.single.txnId, 'a');
      expect(r.allocations.single.amountPaise, 20000);
    });

    test('overpayment leaves an unapplied advance', () {
      final r = AllocationEngine.fifo(
        amountPaise: 120000,
        openInvoices: invoices,
      );
      expect(r.allocations, hasLength(3));
      expect(r.unappliedPaise, 20000);
    });

    test('zero payment allocates nothing', () {
      final r = AllocationEngine.fifo(amountPaise: 0, openInvoices: invoices);
      expect(r.allocations, isEmpty);
      expect(r.unappliedPaise, 0);
    });

    test('skips invoices with zero balance', () {
      final r = AllocationEngine.fifo(
        amountPaise: 10000,
        openInvoices: [
          OpenInvoice(
            txnId: 'x',
            txnNumber: 'INV-9',
            date: DateTime(2026, 1, 1),
            balancePaise: 0,
          ),
          ...invoices,
        ],
      );
      expect(r.allocations.single.txnId, 'a');
    });
  });

  group('AllocationEngine.validateManual', () {
    test('accepts a valid manual split', () {
      final err = AllocationEngine.validateManual(
        amountPaise: 40000,
        openInvoices: invoices,
        allocations: const [
          Allocation(txnId: 'b', txnNumber: 'INV-2', amountPaise: 20000),
          Allocation(txnId: 'c', txnNumber: 'INV-3', amountPaise: 20000),
        ],
      );
      expect(err, isNull);
    });

    test('rejects allocation above invoice balance', () {
      final err = AllocationEngine.validateManual(
        amountPaise: 90000,
        openInvoices: invoices,
        allocations: const [
          Allocation(txnId: 'b', txnNumber: 'INV-2', amountPaise: 25000),
        ],
      );
      expect(err, contains('exceeds'));
    });

    test('rejects totals above payment amount', () {
      final err = AllocationEngine.validateManual(
        amountPaise: 10000,
        openInvoices: invoices,
        allocations: const [
          Allocation(txnId: 'a', txnNumber: 'INV-1', amountPaise: 9000),
          Allocation(txnId: 'b', txnNumber: 'INV-2', amountPaise: 2000),
        ],
      );
      expect(err, contains('exceed'));
    });

    test('rejects unknown invoice', () {
      final err = AllocationEngine.validateManual(
        amountPaise: 10000,
        openInvoices: invoices,
        allocations: const [
          Allocation(txnId: 'zz', txnNumber: 'INV-99', amountPaise: 100),
        ],
      );
      expect(err, contains('Unknown'));
    });
  });

  group('settlementStatusOf', () {
    test('unpaid / partial / paid transitions', () {
      expect(
        settlementStatusOf(grandTotalPaise: 118000, amountSettledPaise: 0),
        SettlementStatus.unpaid,
      );
      expect(
        settlementStatusOf(grandTotalPaise: 118000, amountSettledPaise: 50000),
        SettlementStatus.partial,
      );
      expect(
        settlementStatusOf(
            grandTotalPaise: 118000, amountSettledPaise: 118000),
        SettlementStatus.paid,
      );
    });

    test('zero-total document counts as paid', () {
      expect(
        settlementStatusOf(grandTotalPaise: 0, amountSettledPaise: 0),
        SettlementStatus.paid,
      );
    });
  });

  group('InvoiceNumbering', () {
    test('formats prefix + counter', () {
      expect(InvoiceNumbering.format(prefix: 'INV-', number: 42), 'INV-42');
      expect(InvoiceNumbering.format(prefix: '', number: 7), '7');
    });

    test('parses numeric tails', () {
      expect(InvoiceNumbering.numericTail('INV-42'), 42);
      expect(InvoiceNumbering.numericTail('42'), 42);
      expect(InvoiceNumbering.numericTail('EST/2026/005'), 5);
      expect(InvoiceNumbering.numericTail('INV-'), isNull);
    });

    test('counter key per type and FY', () {
      expect(InvoiceNumbering.counterKey('sale', '2026-27'), 'sale_2026-27');
    });
  });
}
