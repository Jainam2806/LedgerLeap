import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/domain/engine/gst/gst_engine.dart';
import 'package:ledgerleap/domain/engine/reports/gstr.dart';
import 'package:ledgerleap/domain/engine/reports/report_engine.dart';
import 'package:ledgerleap/domain/models/txn.dart';
import 'package:ledgerleap/domain/models/txn_type.dart';

/// Fixture: a small known dataset with hand-computed expected report totals.
List<Txn> fixture() {
  Txn sale({
    required String id,
    required String number,
    required int day,
    String gstin = '',
    String pos = '27',
    bool inter = false,
    required int taxable,
    required int cgst,
    required int sgst,
    required int igst,
    int received = 0,
    int rateBp = 1800,
    String hsn = '1006',
  }) =>
      Txn(
        id: id,
        type: TxnType.sale,
        number: number,
        fy: '2026-27',
        date: DateTime(2026, 7, day),
        partyId: 'p1',
        partySnapshot: PartySnapshot(name: 'Party', gstin: gstin,
            stateCode: pos),
        placeOfSupply: pos,
        isInterState: inter,
        receivedNowPaise: received,
        accountId: received > 0 ? 'cash' : '',
        amountSettledPaise: received,
        lines: [
          TxnLine(
            itemId: 'i1',
            name: 'Rice',
            hsn: hsn,
            qty: 1,
            gstRateBp: rateBp,
            taxableValuePaise: taxable,
            cgstPaise: cgst,
            sgstPaise: sgst,
            igstPaise: igst,
          ),
        ],
        taxSummary: [
          TaxSummaryRow(
            gstRateBp: rateBp,
            taxableValuePaise: taxable,
            cgstPaise: cgst,
            sgstPaise: sgst,
            igstPaise: igst,
            cessPaise: 0,
          ),
        ],
        taxableTotalPaise: taxable,
        taxTotalPaise: cgst + sgst + igst,
        grandTotalPaise: taxable + cgst + sgst + igst,
      );

  return [
    // B2B intra-state: ₹1000 @18% → 90/90.
    sale(
        id: 's1',
        number: 'INV-1',
        day: 1,
        gstin: '27AAPFU0939F1ZV',
        taxable: 100000,
        cgst: 9000,
        sgst: 9000,
        igst: 0),
    // Consumer inter-state small: ₹500 @18% → IGST 90.
    sale(
        id: 's2',
        number: 'INV-2',
        day: 2,
        pos: '29',
        inter: true,
        taxable: 50000,
        cgst: 0,
        sgst: 0,
        igst: 9000,
        received: 59000),
    // Consumer intra B2CS: ₹2000 @5%.
    sale(
        id: 's3',
        number: 'INV-3',
        day: 3,
        taxable: 200000,
        cgst: 5000,
        sgst: 5000,
        igst: 0,
        rateBp: 500,
        hsn: '1701'),
    // Purchase ₹800 @18% (ITC).
    Txn(
      id: 'pur1',
      type: TxnType.purchase,
      number: 'PUR-1',
      fy: '2026-27',
      date: DateTime(2026, 7, 4),
      partyId: 'p2',
      partySnapshot: const PartySnapshot(
          name: 'Supplier', gstin: '24AAPFU0939F1Z0', stateCode: '24'),
      placeOfSupply: '27',
      taxSummary: const [
        TaxSummaryRow(
          gstRateBp: 1800,
          taxableValuePaise: 80000,
          cgstPaise: 7200,
          sgstPaise: 7200,
          igstPaise: 0,
          cessPaise: 0,
        ),
      ],
      taxableTotalPaise: 80000,
      taxTotalPaise: 14400,
      grandTotalPaise: 94400,
    ),
    // Credit note against the B2B sale: ₹200 @18%.
    Txn(
      id: 'cn1',
      type: TxnType.creditNote,
      number: 'CN-1',
      fy: '2026-27',
      date: DateTime(2026, 7, 5),
      partyId: 'p1',
      partySnapshot: const PartySnapshot(
          name: 'Party', gstin: '27AAPFU0939F1ZV', stateCode: '27'),
      placeOfSupply: '27',
      taxSummary: const [
        TaxSummaryRow(
          gstRateBp: 1800,
          taxableValuePaise: 20000,
          cgstPaise: 1800,
          sgstPaise: 1800,
          igstPaise: 0,
          cessPaise: 0,
        ),
      ],
      taxableTotalPaise: 20000,
      taxTotalPaise: 3600,
      grandTotalPaise: 23600,
    ),
    // Expense: rent ₹1500.
    Txn(
      id: 'e1',
      type: TxnType.expense,
      number: 'EXP-1',
      fy: '2026-27',
      date: DateTime(2026, 7, 5),
      accountId: 'cash',
      expenseCategoryName: 'Rent',
      grandTotalPaise: 150000,
    ),
    // Payment-in ₹590 cash.
    Txn(
      id: 'pin1',
      type: TxnType.paymentIn,
      number: 'RCPT-1',
      fy: '2026-27',
      date: DateTime(2026, 7, 6),
      partyId: 'p1',
      accountId: 'cash',
      mode: PaymentMode.cash,
      grandTotalPaise: 59000,
      allocations: const [
        TxnAllocation(txnId: 's1', txnNumber: 'INV-1', amountPaise: 59000),
      ],
    ),
    // A deleted sale that must be ignored everywhere.
    sale(
        id: 'sX',
        number: 'INV-99',
        day: 7,
        taxable: 999999,
        cgst: 0,
        sgst: 0,
        igst: 0)
        .copyWith(isDeleted: true),
  ];
}

void main() {
  final txns = fixture();

  group('ReportEngine', () {
    test('P&L totals', () {
      final pnl = ReportEngine.pnl(txns);
      // Sales 1000+500+2000 = 3500; returns 200 → net 3300.
      expect(pnl.salePaise, 350000);
      expect(pnl.saleReturnsPaise, 20000);
      // Purchases 800, no returns → COGS default 800.
      expect(pnl.purchasePaise, 80000);
      expect(pnl.grossProfitPaise, 250000);
      // Net = gross − expenses 1500 = 1000.
      expect(pnl.expensePaise, 150000);
      expect(pnl.netProfitPaise, 100000);
    });

    test('day book money in/out', () {
      final rows = ReportEngine.dayBook(txns);
      expect(rows, hasLength(7)); // deleted txn excluded
      final totalIn =
          rows.fold(0, (a, r) => a + r.moneyInPaise);
      // received on s2 (59000) + payment-in (59000).
      expect(totalIn, 118000);
      final totalOut = rows.fold(0, (a, r) => a + r.moneyOutPaise);
      expect(totalOut, 150000); // expense
    });

    test('party statement running balance', () {
      final partyTxns =
          txns.where((t) => t.partyId == 'p1').toList();
      final rows = ReportEngine.partyStatement(
        partyTxns: partyTxns,
        openingBalancePaise: 0,
      );
      // s1 +118000, s2 net 0 (fully received), s3 +210000,
      // cn1 −23600, pin1 −59000.
      final last = rows.last;
      expect(last.runningBalancePaise, 118000 + 210000 - 23600 - 59000);
    });

    test('account flows', () {
      final flows = ReportEngine.accountFlows(txns);
      // cash: +59000 (s2 received) −150000 (expense) +59000 (payment-in).
      expect(flows['cash'], -32000);
    });

    test('register totals for sales', () {
      final r = ReportEngine.registerTotals(txns, TxnType.sale);
      expect(r.count, 3);
      expect(r.taxable, 350000);
      expect(r.total, 350000 + 18000 + 9000 + 10000);
    });
  });

  group('GstrEngine', () {
    test('B2B section contains only registered-party sales', () {
      final rows = GstrEngine.b2b(txns);
      expect(rows, hasLength(1));
      expect(rows.single.gstin, '27AAPFU0939F1ZV');
      expect(rows.single.taxableValuePaise, 100000);
      expect(rows.single.ratePct, 18.0);
    });

    test('B2CS aggregates consumer sales by state+rate', () {
      final rows = GstrEngine.b2cs(txns);
      expect(rows, hasLength(2));
      final ka = rows.singleWhere((r) => r.placeOfSupply == '29');
      expect(ka.taxableValuePaise, 50000);
      expect(ka.interState, isTrue);
      final mh = rows.singleWhere((r) => r.placeOfSupply == '27');
      expect(mh.ratePct, 5.0);
      expect(mh.taxableValuePaise, 200000);
    });

    test('CDNR lists credit notes for registered parties', () {
      final rows = GstrEngine.cdnr(txns);
      expect(rows, hasLength(1));
      expect(rows.single.taxableValuePaise, 20000);
    });

    test('HSN summary groups by code+rate', () {
      final rows = GstrEngine.hsnSummary(txns);
      expect(rows, hasLength(2));
      final rice = rows.singleWhere((r) => r.hsn == '1006');
      expect(rice.taxableValuePaise, 150000); // s1 + s2
      expect(rice.qty, 2);
      final sugar = rows.singleWhere((r) => r.hsn == '1701');
      expect(sugar.cgstPaise, 5000);
    });

    test('GSTR-3B nets credit notes and computes ITC', () {
      final s = GstrEngine.gstr3b(txns);
      // Outward: 3500 − 200 = 3300 taxable.
      expect(s.outwardTaxablePaise, 330000);
      expect(s.outwardCgstPaise, 9000 + 5000 - 1800);
      expect(s.outwardIgstPaise, 9000);
      // ITC from the purchase.
      expect(s.itcTaxablePaise, 80000);
      expect(s.itcCgstPaise, 7200);
    });
  });
}
