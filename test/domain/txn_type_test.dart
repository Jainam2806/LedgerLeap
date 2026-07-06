import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerleap/domain/models/txn_type.dart';

void main() {
  group('TxnType configs', () {
    test('every type has a config', () {
      for (final type in TxnType.values) {
        expect(txnTypeConfigs[type], isNotNull, reason: type.name);
        expect(txnTypeConfigs[type]!.type, type);
      }
    });

    test('number prefixes are unique', () {
      final prefixes =
          txnTypeConfigs.values.map((c) => c.numberPrefix).toList();
      expect(prefixes.toSet().length, prefixes.length);
    });

    test('round-trips ids', () {
      for (final type in TxnType.values) {
        expect(TxnType.fromId(type.id), type);
      }
    });

    test('sale and purchase have opposite effects', () {
      final sale = txnTypeConfigs[TxnType.sale]!;
      final purchase = txnTypeConfigs[TxnType.purchase]!;
      expect(sale.stockEffect, -purchase.stockEffect);
      expect(sale.partyBalanceEffect, -purchase.partyBalanceEffect);
    });

    test('returns reverse their source documents', () {
      final sale = txnTypeConfigs[TxnType.sale]!;
      final cn = txnTypeConfigs[TxnType.creditNote]!;
      expect(cn.stockEffect, -sale.stockEffect);
      expect(cn.partyBalanceEffect, -sale.partyBalanceEffect);

      final purchase = txnTypeConfigs[TxnType.purchase]!;
      final dn = txnTypeConfigs[TxnType.debitNote]!;
      expect(dn.stockEffect, -purchase.stockEffect);
      expect(dn.partyBalanceEffect, -purchase.partyBalanceEffect);
    });

    test('non-posting documents have no effects', () {
      for (final t in [
        TxnType.quotation,
        TxnType.proforma,
        TxnType.saleOrder,
        TxnType.purchaseOrder,
        TxnType.deliveryChallan,
      ]) {
        final c = txnTypeConfigs[t]!;
        expect(c.stockEffect, 0, reason: t.name);
        expect(c.partyBalanceEffect, 0, reason: t.name);
        expect(c.settleable, isFalse, reason: t.name);
      }
    });

    test('payments move party balance but not stock', () {
      final pin = txnTypeConfigs[TxnType.paymentIn]!;
      final pout = txnTypeConfigs[TxnType.paymentOut]!;
      expect(pin.partyBalanceEffect, -1);
      expect(pout.partyBalanceEffect, 1);
      expect(pin.stockEffect, 0);
      expect(pout.stockEffect, 0);
    });
  });
}
