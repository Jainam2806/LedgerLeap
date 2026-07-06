import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/data/firestore_paths.dart';
import 'package:ledgerleap/data/txn_writer.dart';
import 'package:ledgerleap/domain/models/txn.dart';
import 'package:ledgerleap/domain/models/txn_type.dart';

void main() {
  const firmId = 'f1';
  late FakeFirebaseFirestore db;
  late TxnWriter writer;

  setUp(() async {
    db = FakeFirebaseFirestore();
    writer = TxnWriter(db);
    await db.doc(FsPaths.party(firmId, 'p1')).set({
      'name': 'Sharma Traders',
      'currentBalance': 0,
      'loyaltyPoints': 0,
    });
    await db.doc(FsPaths.item(firmId, 'i1')).set({
      'name': 'Rice Bag',
      'stockQty': 100,
    });
    await db.doc(FsPaths.account(firmId, 'cash')).set({
      'name': 'Cash',
      'currentBalance': 500000,
    });
  });

  Txn saleTxn({
    String id = 't1',
    int grandTotal = 118000,
    num qty = 2,
    int receivedNow = 0,
  }) =>
      Txn(
        id: id,
        type: TxnType.sale,
        number: 'INV-1',
        fy: '2026-27',
        date: DateTime(2026, 7, 6),
        partyId: 'p1',
        accountId: receivedNow > 0 ? 'cash' : '',
        receivedNowPaise: receivedNow,
        amountSettledPaise: receivedNow,
        lines: [
          TxnLine(
            itemId: 'i1',
            name: 'Rice Bag',
            qty: qty,
            pricePerUnitPaise: 50000,
            gstRateBp: 1800,
            taxableValuePaise: 100000,
            cgstPaise: 9000,
            sgstPaise: 9000,
          ),
        ],
        grandTotalPaise: grandTotal,
        status: receivedNow >= grandTotal ? 'paid' : 'unpaid',
      );

  Future<int> partyBalance() async =>
      ((await db.doc(FsPaths.party(firmId, 'p1')).get())
          .data()!['currentBalance'] as num)
          .toInt();

  Future<num> stockQty() async =>
      (await db.doc(FsPaths.item(firmId, 'i1')).get())
          .data()!['stockQty'] as num;

  Future<int> cashBalance() async =>
      ((await db.doc(FsPaths.account(firmId, 'cash')).get())
          .data()!['currentBalance'] as num)
          .toInt();

  Future<int> statsField(String field) async {
    final snap = await db.doc(FsPaths.statsMonth(firmId, '202607')).get();
    if (!snap.exists) return 0;
    return ((snap.data()!)[field] as num?)?.toInt() ?? 0;
  }

  group('TxnWriter — sale lifecycle', () {
    test('create posts stock, balance and stats', () async {
      await writer.create(firmId: firmId, txn: saleTxn());

      expect(await partyBalance(), 118000);
      expect(await stockQty(), 98);
      expect(await statsField('saleTotal'), 118000);
      expect(await statsField('txnCount'), 1);

      final moves = await db
          .collection(FsPaths.stockMoves(firmId))
          .where('txnId', isEqualTo: 't1')
          .get();
      expect(moves.docs, hasLength(1));
      expect(moves.docs.single.data()['qtyDelta'], -2);

      final counter =
          await db.doc(FsPaths.counter(firmId, 'sale_2026-27')).get();
      expect(counter.data()!['next'], 2);
    });

    test('edit reposts deltas exactly', () async {
      final original = saleTxn();
      await writer.create(firmId: firmId, txn: original);

      // Change qty 2 → 5 and total 1180 → 2950.
      final edited = original.copyWith(
        grandTotalPaise: 295000,
        lines: [original.lines.single.copyWith(qty: 5)],
      );
      await writer.update(firmId: firmId, oldTxn: original, newTxn: edited);

      expect(await partyBalance(), 295000);
      expect(await stockQty(), 95);
      expect(await statsField('saleTotal'), 295000);
      expect(await statsField('txnCount'), 1);

      final moves = await db
          .collection(FsPaths.stockMoves(firmId))
          .where('txnId', isEqualTo: 't1')
          .get();
      expect(moves.docs, hasLength(1));
      expect(moves.docs.single.data()['qtyDelta'], -5);
    });

    test('delete restores the world to pre-create state', () async {
      final txn = saleTxn(receivedNow: 50000);
      await writer.create(firmId: firmId, txn: txn);
      await writer.delete(firmId: firmId, txn: txn);

      expect(await partyBalance(), 0);
      expect(await stockQty(), 100);
      expect(await cashBalance(), 500000);
      expect(await statsField('saleTotal'), 0);
      expect(await statsField('txnCount'), 0);

      final moves = await db
          .collection(FsPaths.stockMoves(firmId))
          .where('txnId', isEqualTo: 't1')
          .get();
      expect(moves.docs, isEmpty);

      final doc = await db.doc(FsPaths.txn(firmId, 't1')).get();
      expect(doc.data()!['isDeleted'], isTrue);
    });

    test('cash sale hits the account and nets party balance', () async {
      await writer.create(
        firmId: firmId,
        txn: saleTxn(receivedNow: 118000),
      );
      expect(await partyBalance(), 0); // fully settled at counter
      expect(await cashBalance(), 618000);
    });
  });

  group('TxnWriter — payments and allocation', () {
    test('payment-in settles invoices FIFO and updates status', () async {
      await writer.create(firmId: firmId, txn: saleTxn());

      final payment = Txn(
        id: 'pay1',
        type: TxnType.paymentIn,
        number: 'RCPT-1',
        fy: '2026-27',
        date: DateTime(2026, 7, 7),
        partyId: 'p1',
        accountId: 'cash',
        mode: PaymentMode.cash,
        grandTotalPaise: 50000,
        allocations: const [
          TxnAllocation(txnId: 't1', txnNumber: 'INV-1', amountPaise: 50000),
        ],
      );
      await writer.create(firmId: firmId, txn: payment);

      expect(await partyBalance(), 68000);
      expect(await cashBalance(), 550000);

      final invoice = await db.doc(FsPaths.txn(firmId, 't1')).get();
      expect(invoice.data()!['amountSettled'], 50000);
      expect(invoice.data()!['status'], 'partial');

      // Second payment completes it.
      final payment2 = payment.copyWith(
        id: 'pay2',
        grandTotalPaise: 68000,
        allocations: const [
          TxnAllocation(txnId: 't1', txnNumber: 'INV-1', amountPaise: 68000),
        ],
      );
      await writer.create(firmId: firmId, txn: payment2);

      expect(await partyBalance(), 0);
      final settled = await db.doc(FsPaths.txn(firmId, 't1')).get();
      expect(settled.data()!['status'], 'paid');
    });

    test('deleting a payment reopens the invoice', () async {
      await writer.create(firmId: firmId, txn: saleTxn());
      final payment = Txn(
        id: 'pay1',
        type: TxnType.paymentIn,
        number: 'RCPT-1',
        fy: '2026-27',
        date: DateTime(2026, 7, 7),
        partyId: 'p1',
        accountId: 'cash',
        mode: PaymentMode.cash,
        grandTotalPaise: 118000,
        allocations: const [
          TxnAllocation(txnId: 't1', txnNumber: 'INV-1', amountPaise: 118000),
        ],
      );
      await writer.create(firmId: firmId, txn: payment);
      expect((await db.doc(FsPaths.txn(firmId, 't1')).get())
          .data()!['status'], 'paid');

      await writer.delete(firmId: firmId, txn: payment);
      final invoice = await db.doc(FsPaths.txn(firmId, 't1')).get();
      expect(invoice.data()!['amountSettled'], 0);
      expect(invoice.data()!['status'], 'unpaid');
      expect(await partyBalance(), 118000);
      expect(await cashBalance(), 500000);
    });

    test('undeposited cheque skips the bank account', () async {
      await writer.create(firmId: firmId, txn: saleTxn());
      final chequePayment = Txn(
        id: 'pay1',
        type: TxnType.paymentIn,
        number: 'RCPT-1',
        fy: '2026-27',
        date: DateTime(2026, 7, 7),
        partyId: 'p1',
        accountId: 'cash',
        mode: PaymentMode.cheque,
        chequeStatus: ChequeStatus.open,
        grandTotalPaise: 118000,
        allocations: const [
          TxnAllocation(txnId: 't1', txnNumber: 'INV-1', amountPaise: 118000),
        ],
      );
      await writer.create(firmId: firmId, txn: chequePayment);

      expect(await cashBalance(), 500000); // not deposited yet
      expect(await partyBalance(), 0); // but party is settled

      // Deposit the cheque.
      final deposited = chequePayment.copyWith(
        chequeStatus: ChequeStatus.deposited,
        chequeDepositDate: DateTime(2026, 7, 9),
      );
      await writer.update(
          firmId: firmId, oldTxn: chequePayment, newTxn: deposited);
      expect(await cashBalance(), 618000);

      // Bounce voids everything.
      final bounced = deposited.copyWith(chequeStatus: ChequeStatus.bounced);
      await writer.update(firmId: firmId, oldTxn: deposited, newTxn: bounced);
      expect(await cashBalance(), 500000);
      expect(await partyBalance(), 118000);
      final invoice = await db.doc(FsPaths.txn(firmId, 't1')).get();
      expect(invoice.data()!['status'], 'unpaid');
    });
  });

  group('TxnWriter — other voucher types', () {
    test('purchase increases stock and creates payable', () async {
      final purchase = Txn(
        id: 'pur1',
        type: TxnType.purchase,
        number: 'PUR-1',
        fy: '2026-27',
        date: DateTime(2026, 7, 6),
        partyId: 'p1',
        lines: const [
          TxnLine(
            itemId: 'i1',
            name: 'Rice Bag',
            qty: 10,
            pricePerUnitPaise: 40000,
            taxableValuePaise: 400000,
          ),
        ],
        grandTotalPaise: 400000,
      );
      await writer.create(firmId: firmId, txn: purchase);

      expect(await stockQty(), 110);
      expect(await partyBalance(), -400000); // firm owes the party
      expect(await statsField('purchaseTotal'), 400000);
    });

    test('quotation has zero side effects', () async {
      final quote = Txn(
        id: 'q1',
        type: TxnType.quotation,
        number: 'EST-1',
        fy: '2026-27',
        date: DateTime(2026, 7, 6),
        partyId: 'p1',
        lines: const [
          TxnLine(itemId: 'i1', name: 'Rice Bag', qty: 5,
              taxableValuePaise: 250000),
        ],
        grandTotalPaise: 295000,
      );
      await writer.create(firmId: firmId, txn: quote);

      expect(await partyBalance(), 0);
      expect(await stockQty(), 100);
      final moves = await db.collection(FsPaths.stockMoves(firmId)).get();
      expect(moves.docs, isEmpty);
    });

    test('expense and transfer move accounts only', () async {
      await db.doc(FsPaths.account(firmId, 'bank')).set({
        'name': 'Bank',
        'currentBalance': 1000000,
      });

      final expense = Txn(
        id: 'e1',
        type: TxnType.expense,
        number: 'EXP-1',
        fy: '2026-27',
        date: DateTime(2026, 7, 6),
        accountId: 'cash',
        expenseCategoryName: 'Rent',
        grandTotalPaise: 200000,
      );
      await writer.create(firmId: firmId, txn: expense);
      expect(await cashBalance(), 300000);
      expect(await statsField('expenseTotal'), 200000);

      final transfer = Txn(
        id: 'tr1',
        type: TxnType.transfer,
        number: 'TRF-1',
        fy: '2026-27',
        date: DateTime(2026, 7, 6),
        fromAccountId: 'bank',
        toAccountId: 'cash',
        grandTotalPaise: 100000,
      );
      await writer.create(firmId: firmId, txn: transfer);
      expect(await cashBalance(), 400000);
      final bank = await db.doc(FsPaths.account(firmId, 'bank')).get();
      expect(bank.data()!['currentBalance'], 900000);
    });
  });
}
