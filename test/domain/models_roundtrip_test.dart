import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/domain/models/account.dart';
import 'package:ledgerleap/domain/models/firm.dart';
import 'package:ledgerleap/domain/models/item.dart';
import 'package:ledgerleap/domain/models/party.dart';
import 'package:ledgerleap/domain/models/txn.dart';
import 'package:ledgerleap/domain/models/txn_type.dart';

void main() {
  group('model map round-trips', () {
    test('Party', () {
      final party = Party(
        id: 'p1',
        name: 'Sharma Traders',
        type: PartyType.both,
        gstin: '27AAPFU0939F1ZV',
        gstType: GstRegistrationType.regular,
        stateCode: '27',
        billingAddress: const Address(
          line1: '12 Market Rd',
          city: 'Pune',
          pincode: '411001',
          stateCode: '27',
        ),
        phone: '9812345678',
        openingBalancePaise: 250000,
        openingBalanceType: OpeningBalanceType.payable,
        openingBalanceAsOf: DateTime(2026, 4, 1),
        creditLimitEnabled: true,
        creditLimitPaise: 10000000,
        priceLevel: PriceLevel.wholesale,
        currentBalancePaise: -250000,
        loyaltyPoints: 12.5,
      );
      final restored = Party.fromMap('p1', party.toMap());
      expect(restored, party);
      expect(restored.signedOpeningBalancePaise, -250000);
    });

    test('Item', () {
      final item = Item(
        id: 'i1',
        name: 'Basmati Rice 5kg',
        code: '8901234567890',
        hsn: '1006',
        baseUnit: 'BAG',
        secondaryUnit: 'CTN',
        conversionRate: 8,
        salePricePaise: 65000,
        wholesalePricePaise: 60000,
        wholesaleMinQty: 10,
        purchasePricePaise: 52000,
        gstRateBp: 500,
        openingStock: 40,
        openingStockRatePaise: 52000,
        openingStockAsOf: DateTime(2026, 4, 1),
        minStock: 10,
        stockQty: 32,
        batchTrackingEnabled: true,
      );
      expect(Item.fromMap('i1', item.toMap()), item);
      expect(item.isLowStock, isFalse);
      expect(item.copyWith(stockQty: 5).isLowStock, isTrue);
    });

    test('services never report low stock', () {
      const service = Item(
        id: 's1',
        name: 'Installation',
        type: ItemType.service,
        minStock: 5,
        stockQty: 0,
      );
      expect(service.isLowStock, isFalse);
    });

    test('Firm + settings', () {
      final firm = Firm(
        id: 'f1',
        name: 'LedgerLeap Demo Store',
        legalName: 'Demo Retail Pvt Ltd',
        gstin: '27AAPFU0939F1ZV',
        pan: 'AAPFU0939F',
        address: const Address(city: 'Mumbai', stateCode: '27'),
        settings: const FirmSettings(
          invoicePrefixes: {'sale': 'INV-'},
          roundOffEnabled: true,
          upiId: 'demo@upi',
          thermalPaperWidthMm: 80,
        ),
      );
      final restored = Firm.fromMap('f1', firm.toMap());
      expect(restored, firm);
      expect(restored.stateCode, '27');
    });

    test('Member', () {
      const member = Member(
        uid: 'u1',
        role: MemberRole.salesman,
        email: 'staff@example.com',
        status: 'active',
      );
      expect(Member.fromMap('u1', member.toMap()), member);
      expect(member.isActive, isTrue);
    });

    test('Account', () {
      final account = Account(
        id: 'a1',
        name: 'HDFC Current',
        type: AccountType.bank,
        openingBalancePaise: 50000000,
        openingBalanceAsOf: DateTime(2026, 4, 1),
        bankName: 'HDFC Bank',
        accountNumber: '50200012345678',
        ifsc: 'HDFC0001234',
        currentBalancePaise: 61200000,
      );
      expect(Account.fromMap('a1', account.toMap()), account);
    });

    test('Txn with lines, allocations and cheque fields', () {
      final txn = Txn(
        id: 't1',
        type: TxnType.sale,
        number: 'INV-42',
        numberPrefix: 'INV-',
        fy: '2026-27',
        date: DateTime(2026, 7, 6),
        dueDate: DateTime(2026, 8, 5),
        partyId: 'p1',
        partySnapshot: const PartySnapshot(
          name: 'Sharma Traders',
          gstin: '27AAPFU0939F1ZV',
          stateCode: '27',
        ),
        placeOfSupply: '27',
        lines: [
          const TxnLine(
            itemId: 'i1',
            name: 'Basmati Rice 5kg',
            hsn: '1006',
            qty: 2,
            unit: 'BAG',
            pricePerUnitPaise: 65000,
            gstRateBp: 500,
            taxableValuePaise: 130000,
            cgstPaise: 3250,
            sgstPaise: 3250,
          ),
        ],
        subtotalPaise: 130000,
        taxableTotalPaise: 130000,
        taxTotalPaise: 6500,
        grandTotalPaise: 136500,
        amountSettledPaise: 100000,
        status: 'partial',
        createdBy: 'u1',
      );
      final restored = Txn.fromMap('t1', txn.toMap());
      expect(restored, txn);
      expect(restored.balancePaise, 36500);
      expect(restored.lines.single.lineTotalPaise, 136500);
    });

    test('payment txn round-trip', () {
      final payment = Txn(
        id: 't2',
        type: TxnType.paymentIn,
        number: 'RCPT-7',
        fy: '2026-27',
        date: DateTime(2026, 7, 6),
        partyId: 'p1',
        accountId: 'a1',
        mode: PaymentMode.cheque,
        chequeNo: '000123',
        chequeDate: DateTime(2026, 7, 10),
        chequeStatus: ChequeStatus.open,
        allocations: const [
          TxnAllocation(txnId: 't1', txnNumber: 'INV-42', amountPaise: 100000),
        ],
        grandTotalPaise: 100000,
      );
      expect(Txn.fromMap('t2', payment.toMap()), payment);
    });

    test('unit conversion on lines', () {
      const line = TxnLine(qty: 3, unit: 'CTN', unitsPerBase: 8);
      expect(line.baseQty, 24);
    });
  });
}
